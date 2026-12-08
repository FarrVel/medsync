import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/medicine.dart';
import '../models/schedule.dart';
import '../repositories/medicine_repository.dart';
import '../repositories/schedule_repository.dart';
import '../services/notification_service.dart';

class MedicineProvider extends ChangeNotifier {
  final MedicineRepository _medicineRepository;
  final ScheduleRepository _scheduleRepository;
  final NotificationService _notificationService;

  List<Medicine> _medicines = [];
  String _searchQuery = '';
  String _stockFilter = 'Semua';
  String _drugCategoryFilter = 'Semua';
  bool _isLoading = false;

  MedicineProvider({
    MedicineRepository? medicineRepository,
    ScheduleRepository? scheduleRepository,
    NotificationService? notificationService,
  })  : _medicineRepository = medicineRepository ?? MedicineRepository(),
        _scheduleRepository = scheduleRepository ?? ScheduleRepository(),
        _notificationService =
            notificationService ?? NotificationService.instance;

  List<Medicine> get medicines => List.unmodifiable(_medicines);
  String get searchQuery => _searchQuery;
  String get stockFilter => _stockFilter;
  String get drugCategoryFilter => _drugCategoryFilter;
  bool get isLoading => _isLoading;

  List<Medicine> get filteredMedicines {
    final query = _searchQuery.trim().toLowerCase();

    return _medicines.where((medicine) {
      final matchesSearch =
          query.isEmpty || medicine.name.toLowerCase().contains(query);

      final matchesStock =
          _stockFilter == 'Semua' || medicine.stockStatus == _stockFilter;

      final matchesDrugCategory = _drugCategoryFilter == 'Semua' ||
          medicine.drugCategory == _drugCategoryFilter;

      return matchesSearch && matchesStock && matchesDrugCategory;
    }).toList();
  }

  List<Medicine> get alertMedicines {
    final now = DateTime.now();
    return _medicines
        .where((m) => m.needsStockAlert || m.needsExpiryAlert(now))
        .toList();
  }

  Map<String, int> get stockDistribution {
    var aman = 0;
    var menipis = 0;
    var habis = 0;

    for (final med in _medicines) {
      switch (med.stockStatus) {
        case StockStatuses.aman:
          aman++;
          break;
        case StockStatuses.menipis:
          menipis++;
          break;
        case StockStatuses.habis:
          habis++;
          break;
      }
    }

    return {
      StockStatuses.aman: aman,
      StockStatuses.menipis: menipis,
      StockStatuses.habis: habis,
    };
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setStockFilter(String filter) {
    if (_stockFilter == filter) return;
    _stockFilter = filter;
    notifyListeners();
  }

  void setDrugCategoryFilter(String filter) {
    if (_drugCategoryFilter == filter) return;
    _drugCategoryFilter = filter;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _stockFilter = 'Semua';
    _drugCategoryFilter = 'Semua';
    notifyListeners();
  }

  Future<void> loadMedicines() async {
    _isLoading = true;
    notifyListeners();
    try {
      _medicines = await _medicineRepository.getAllMedicines();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Schedule>> getSchedulesForMedicine(int medicineId) {
    return _scheduleRepository.getSchedulesForMedicine(medicineId);
  }

  Future<bool> addMedicineWithSchedules({
    required Medicine medicine,
    required List<Schedule> schedules,
  }) async {
    var permissionGranted = true;
    final hasActiveReminder = schedules.any((s) => s.reminderEnabled);
    if (hasActiveReminder) {
      permissionGranted =
          await _notificationService.requestPermissionsIfNeeded();
    }

    final result = await _medicineRepository.insertMedicineWithSchedules(
      medicine,
      schedules,
    );

    if (permissionGranted) {
      for (final schedule in result.schedules) {
        if (schedule.reminderEnabled) {
          await _notificationService.scheduleDailyReminder(
            schedule: schedule,
            medicine: result.medicine,
          );
        }
      }
    }

    await loadMedicines();
    return permissionGranted;
  }

  Future<bool> updateMedicineWithSchedules({
    required Medicine medicine,
    required List<Schedule> schedules,
  }) async {
    var permissionGranted = true;
    final hasActiveReminder = schedules.any((s) => s.reminderEnabled);
    if (hasActiveReminder) {
      permissionGranted =
          await _notificationService.requestPermissionsIfNeeded();
    }

    final result = await _medicineRepository.updateMedicineWithSchedules(
      medicine,
      schedules,
    );

    await _notificationService
        .cancelMultipleReminders(result.deletedScheduleIds);

    for (final schedule in result.schedules) {
      if (schedule.id == null) continue;
      if (schedule.reminderEnabled && permissionGranted) {
        await _notificationService.scheduleDailyReminder(
          schedule: schedule,
          medicine: result.medicine,
        );
      } else {
        await _notificationService.cancelReminder(schedule.id!);
      }
    }

    await loadMedicines();
    return permissionGranted;
  }

  Future<void> deleteMedicine(int medicineId) async {
    final deletedScheduleIds =
        await _medicineRepository.deleteMedicine(medicineId);
    await _notificationService.cancelMultipleReminders(deletedScheduleIds);
    await loadMedicines();
  }

  Future<void> restockMedicine({
    required int medicineId,
    required double addedAmount,
    DateTime? timestamp,
  }) async {
    final now = timestamp ?? DateTime.now();
    final logDate = DateFormat('yyyy-MM-dd').format(now);
    final logTime = DateFormat('HH:mm').format(now);

    await _medicineRepository.restockMedicine(
      medicineId: medicineId,
      addedAmount: addedAmount,
      logDate: logDate,
      logTime: logTime,
    );
    await loadMedicines();
  }
}
