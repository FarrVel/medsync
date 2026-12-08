import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medsync/database/database_helper.dart';
import 'package:medsync/models/consumption_log.dart';
import 'package:medsync/models/medicine.dart';
import 'package:medsync/models/schedule.dart';
import 'package:medsync/providers/medicine_provider.dart';
import 'package:medsync/providers/schedule_provider.dart';
import 'package:medsync/providers/theme_provider.dart';
import 'package:medsync/repositories/log_repository.dart';
import 'package:medsync/repositories/medicine_repository.dart';
import 'package:medsync/repositories/schedule_repository.dart';
import 'package:medsync/services/notification_service.dart';
import 'package:medsync/widgets/drug_category_badge.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  late String dbFilePath;
  late DatabaseHelper dbHelper;
  late MedicineRepository medicineRepo;
  late ScheduleRepository scheduleRepo;
  late LogRepository logRepo;
  late MedicineProvider medicineProvider;
  late ScheduleProvider scheduleProvider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('medsync_test_');
    dbFilePath = p.join(tempDir.path, 'medsync.db');
    dbHelper = DatabaseHelper.customPath(dbFilePath);
    medicineRepo = MedicineRepository(dbHelper: dbHelper);
    scheduleRepo = ScheduleRepository(dbHelper: dbHelper);
    logRepo = LogRepository(dbHelper: dbHelper);

    final noopNotif = NotificationService.noop();
    medicineProvider = MedicineProvider(
      medicineRepository: medicineRepo,
      scheduleRepository: scheduleRepo,
      notificationService: noopNotif,
    );
    scheduleProvider = ScheduleProvider(
      scheduleRepository: scheduleRepo,
      logRepository: logRepo,
      notificationService: noopNotif,
    );
  });

  tearDown(() async {
    await dbHelper.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'TC-02, TC-05 & TC-10: Create 3 drug categories, search real-time, and combine filters',
    () async {
      await medicineProvider.addMedicineWithSchedules(
        medicine: const Medicine(
          name: 'Paracetamol 500mg',
          drugCategory: DrugCategories.bebas,
          category: DosageForms.tablet,
          usageRule: UsageRules.sesudahMakan,
          dose: 1,
          stock: 12,
          minStock: 4,
          expiryDate: '2027-12-31',
        ),
        schedules: const [Schedule(medicineId: 0, time: '08:00')],
      );

      await medicineProvider.addMedicineWithSchedules(
        medicine: const Medicine(
          name: 'OBH Combi Batuk',
          drugCategory: DrugCategories.bebasTerbatas,
          category: DosageForms.sirup,
          usageRule: UsageRules.sesudahMakan,
          dose: 5,
          stock: 15,
          minStock: 15,
          expiryDate: '2027-06-30',
        ),
        schedules: const [Schedule(medicineId: 0, time: '13:00')],
      );

      await medicineProvider.addMedicineWithSchedules(
        medicine: const Medicine(
          name: 'Amoxicillin 500mg',
          drugCategory: DrugCategories.keras,
          category: DosageForms.kapsul,
          usageRule: UsageRules.sesudahMakan,
          dose: 1,
          stock: 0,
          minStock: 3,
          expiryDate: '2027-09-15',
        ),
        schedules: const [Schedule(medicineId: 0, time: '20:00')],
      );

      expect(medicineProvider.medicines.length, 3);
      expect(
        medicineProvider.stockDistribution,
        equals({
          StockStatuses.aman: 1,
          StockStatuses.menipis: 1,
          StockStatuses.habis: 1,
        }),
      );

      // Real-time case-insensitive search (TC-10)
      medicineProvider.setSearchQuery('para');
      expect(medicineProvider.filteredMedicines.length, 1);
      expect(medicineProvider.filteredMedicines.first.name, 'Paracetamol 500mg');

      // Combined stock + drug category filters
      medicineProvider.resetFilters();
      medicineProvider.setStockFilter(StockStatuses.menipis);
      medicineProvider.setDrugCategoryFilter(DrugCategories.bebasTerbatas);
      expect(medicineProvider.filteredMedicines.length, 1);
      expect(medicineProvider.filteredMedicines.first.name, 'OBH Combi Batuk');
    },
  );

  test(
    'TC-04 & TC-08: Transactional auto-deduct, rollback, and insufficient stock protection',
    () async {
      final fixedDate = DateTime(2026, 12, 8, 9, 0);

      await medicineProvider.addMedicineWithSchedules(
        medicine: const Medicine(
          name: 'Cetirizine 10mg',
          drugCategory: DrugCategories.bebasTerbatas,
          category: DosageForms.tablet,
          usageRule: UsageRules.sebelumMakan,
          dose: 2,
          stock: 3,
          minStock: 2,
          expiryDate: '2027-05-01',
        ),
        schedules: const [
          Schedule(medicineId: 0, time: '08:00'),
          Schedule(medicineId: 0, time: '20:00'),
        ],
      );

      await scheduleProvider.refreshAll(fixedDate);
      expect(scheduleProvider.totalTodaySchedules, 2);
      expect(scheduleProvider.todayCompliancePercentage, 0.0);

      final firstItem = scheduleProvider.dailySchedules[0];
      final secondItem = scheduleProvider.dailySchedules[1];

      // Confirm first schedule as Sudah Diminum -> stock 3 - 2 = 1
      await scheduleProvider.updateConsumptionStatus(
        medicineId: firstItem.medicine.id!,
        scheduleId: firstItem.schedule.id!,
        newStatus: ConsumptionStatuses.sudahDiminum,
        timestamp: fixedDate,
      );
      await medicineProvider.loadMedicines();

      expect(medicineProvider.medicines.first.stock, 1.0);
      expect(scheduleProvider.todayCompliancePercentage, 50.0);

      // Second schedule needs dose 2, only 1 left -> rejected & stock remains 1
      await expectLater(
        () => scheduleProvider.updateConsumptionStatus(
          medicineId: secondItem.medicine.id!,
          scheduleId: secondItem.schedule.id!,
          newStatus: ConsumptionStatuses.sudahDiminum,
          timestamp: fixedDate,
        ),
        throwsA(isA<InsufficientStockException>()),
      );
      await medicineProvider.loadMedicines();
      expect(medicineProvider.medicines.first.stock, 1.0);

      // Reverting first schedule back to Belum Diminum refunds stock (1 + 2 = 3)
      // and deletes the consumption log row (PRD 6.1).
      await scheduleProvider.updateConsumptionStatus(
        medicineId: firstItem.medicine.id!,
        scheduleId: firstItem.schedule.id!,
        newStatus: ConsumptionStatuses.belumDiminum,
        timestamp: fixedDate,
      );
      await medicineProvider.loadMedicines();
      expect(medicineProvider.medicines.first.stock, 3.0);
      expect(scheduleProvider.historyLogs, isEmpty);
    },
  );

  test(
    'TC-06, TC-07 & TC-12: Edit schedules preserving logs, quick restock, persistence, and cascade delete',
    () async {
      final fixedDate = DateTime(2026, 12, 8, 10, 30);

      await medicineProvider.addMedicineWithSchedules(
        medicine: const Medicine(
          name: 'Vitamin C 500mg',
          drugCategory: DrugCategories.bebas,
          category: DosageForms.tablet,
          usageRule: UsageRules.sesudahMakan,
          dose: 1,
          stock: 2,
          minStock: 5,
          expiryDate: '2027-08-01',
        ),
        schedules: const [Schedule(medicineId: 0, time: '07:00')],
      );
      await scheduleProvider.refreshAll(fixedDate);

      final med = medicineProvider.medicines.first;
      final sched = scheduleProvider.dailySchedules.first.schedule;

      // Take dose -> stock becomes 1
      await scheduleProvider.updateConsumptionStatus(
        medicineId: med.id!,
        scheduleId: sched.id!,
        newStatus: ConsumptionStatuses.sudahDiminum,
        timestamp: fixedDate,
      );

      // Quick restock +10 -> stock becomes 11 and logs Restock
      await medicineProvider.restockMedicine(
        medicineId: med.id!,
        addedAmount: 10,
        timestamp: fixedDate,
      );
      await scheduleProvider.refreshAll(fixedDate);

      expect(medicineProvider.medicines.first.stock, 11.0);
      expect(
        scheduleProvider.historyLogs
            .any((l) => l.logType == LogTypes.restock && l.amount == 10.0),
        isTrue,
      );

      // Update schedule to a brand new schedule (removing old schedule) ->
      // history log must NOT be lost (ON DELETE SET NULL, FR-04).
      final updatedMed = medicineProvider.medicines.first.copyWith(dose: 2);
      await medicineProvider.updateMedicineWithSchedules(
        medicine: updatedMed,
        schedules: const [Schedule(medicineId: 0, time: '09:30')],
      );
      await scheduleProvider.refreshAll(fixedDate);
      expect(scheduleProvider.historyLogs.length, 2);

      // Close and reopen SQLite file to verify persistence (TC-12)
      await dbHelper.close();
      final reopenedHelper = DatabaseHelper.customPath(dbFilePath);
      final reopenedRepo = MedicineRepository(dbHelper: reopenedHelper);
      final persisted = await reopenedRepo.getAllMedicines();
      expect(persisted.length, 1);
      expect(persisted.first.stock, 11.0);

      // Delete medicine -> cascades schedules and logs (TC-07)
      await reopenedRepo.deleteMedicine(persisted.first.id!);
      final afterDelete = await reopenedRepo.getAllMedicines();
      final logsAfterDelete =
          await LogRepository(dbHelper: reopenedHelper).getLogs();
      expect(afterDelete, isEmpty);
      expect(logsAfterDelete, isEmpty);
      await reopenedHelper.close();
    },
  );

  testWidgets(
    'TC-05 & TC-11: DrugCategoryBadge renders K for Obat Keras and ThemeProvider toggles Dark Mode',
    (tester) async {
      final themeProvider = ThemeProvider();
      expect(themeProvider.themeMode, ThemeMode.system);
      themeProvider.toggleTheme(Brightness.light);
      expect(themeProvider.themeMode, ThemeMode.dark);
      themeProvider.toggleTheme(Brightness.dark);
      expect(themeProvider.themeMode, ThemeMode.light);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                DrugCategoryBadge(drugCategory: DrugCategories.bebas),
                DrugCategoryBadge(drugCategory: DrugCategories.bebasTerbatas),
                DrugCategoryBadge(drugCategory: DrugCategories.keras),
                StockStatusChip(status: StockStatuses.menipis),
              ],
            ),
          ),
        ),
      );

      expect(find.text('K'), findsOneWidget);
      expect(find.text('Stok Menipis'), findsOneWidget);
    },
  );
}
