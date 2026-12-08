import '../database/database_helper.dart';
import '../models/consumption_log.dart';
import '../models/medicine.dart';
import '../models/schedule.dart';

class MedicineRepository {
  final DatabaseHelper _dbHelper;

  MedicineRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<Medicine>> getAllMedicines() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'medicines',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(Medicine.fromMap).toList();
  }

  Future<Medicine?> getMedicineById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'medicines',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Medicine.fromMap(rows.first);
  }

  Future<({Medicine medicine, List<Schedule> schedules})>
      insertMedicineWithSchedules(
    Medicine medicine,
    List<Schedule> schedules,
  ) async {
    final db = await _dbHelper.database;

    return db.transaction((txn) async {
      final medicineId = await txn.insert('medicines', medicine.toMap());
      final savedMedicine = medicine.copyWith(id: medicineId);

      final savedSchedules = <Schedule>[];
      for (final schedule in schedules) {
        final scheduleToSave = schedule.copyWith(medicineId: medicineId);
        final map = scheduleToSave.toMap()..remove('id');
        final scheduleId = await txn.insert('schedules', map);
        savedSchedules.add(scheduleToSave.copyWith(id: scheduleId));
      }

      return (medicine: savedMedicine, schedules: savedSchedules);
    });
  }

  Future<
      ({
        Medicine medicine,
        List<Schedule> schedules,
        List<int> deletedScheduleIds,
      })> updateMedicineWithSchedules(
    Medicine medicine,
    List<Schedule> schedules,
  ) async {
    final medicineId = medicine.id;
    if (medicineId == null) {
      throw ArgumentError('Medicine ID tidak boleh kosong saat update.');
    }

    final db = await _dbHelper.database;

    return db.transaction((txn) async {
      await txn.update(
        'medicines',
        medicine.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [medicineId],
      );

      final existingRows = await txn.query(
        'schedules',
        where: 'medicine_id = ?',
        whereArgs: [medicineId],
      );
      final existingIds =
          existingRows.map((row) => row['id'] as int).toSet();

      final incomingIds =
          schedules.where((s) => s.id != null).map((s) => s.id!).toSet();
      final deletedScheduleIds = existingIds.difference(incomingIds).toList();

      for (final deletedId in deletedScheduleIds) {
        await txn.delete(
          'schedules',
          where: 'id = ?',
          whereArgs: [deletedId],
        );
      }

      final savedSchedules = <Schedule>[];
      for (final schedule in schedules) {
        final normalized = schedule.copyWith(medicineId: medicineId);
        if (normalized.id != null && existingIds.contains(normalized.id)) {
          await txn.update(
            'schedules',
            normalized.toMap()..remove('id'),
            where: 'id = ?',
            whereArgs: [normalized.id],
          );
          savedSchedules.add(normalized);
        } else {
          final map = normalized.toMap()..remove('id');
          final newId = await txn.insert('schedules', map);
          savedSchedules.add(normalized.copyWith(id: newId));
        }
      }

      return (
        medicine: medicine,
        schedules: savedSchedules,
        deletedScheduleIds: deletedScheduleIds,
      );
    });
  }

  Future<List<int>> deleteMedicine(int medicineId) async {
    final db = await _dbHelper.database;

    return db.transaction((txn) async {
      final scheduleRows = await txn.query(
        'schedules',
        columns: ['id'],
        where: 'medicine_id = ?',
        whereArgs: [medicineId],
      );
      final scheduleIds = scheduleRows.map((r) => r['id'] as int).toList();

      await txn.delete(
        'medicines',
        where: 'id = ?',
        whereArgs: [medicineId],
      );

      return scheduleIds;
    });
  }

  Future<Medicine> restockMedicine({
    required int medicineId,
    required double addedAmount,
    required String logDate,
    required String logTime,
  }) async {
    if (addedAmount <= 0) {
      throw ArgumentError('Jumlah restock harus lebih dari 0.');
    }

    final db = await _dbHelper.database;

    return db.transaction((txn) async {
      final rows = await txn.query(
        'medicines',
        where: 'id = ?',
        whereArgs: [medicineId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw StateError('Data obat tidak ditemukan.');
      }

      final currentMedicine = Medicine.fromMap(rows.first);
      final newStock = currentMedicine.stock + addedAmount;

      await txn.update(
        'medicines',
        {'stock': newStock},
        where: 'id = ?',
        whereArgs: [medicineId],
      );

      final restockLog = ConsumptionLog(
        medicineId: medicineId,
        scheduleId: null,
        logType: LogTypes.restock,
        status: '',
        amount: addedAmount,
        logDate: logDate,
        logTime: logTime,
      );
      await txn.insert('consumption_logs', restockLog.toMap());

      return currentMedicine.copyWith(stock: newStock);
    });
  }
}
