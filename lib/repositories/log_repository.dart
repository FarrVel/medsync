import '../database/database_helper.dart';
import '../models/consumption_log.dart';
import '../models/medicine.dart';
import '../models/schedule.dart';

class InsufficientStockException implements Exception {
  final String message;

  const InsufficientStockException(this.message);

  @override
  String toString() => message;
}

class LogRepository {
  final DatabaseHelper _dbHelper;

  LogRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<void> updateScheduleConsumptionStatus({
    required int medicineId,
    required int scheduleId,
    required String newStatus,
    required String logDate,
    required String logTime,
  }) async {
    if (!ConsumptionStatuses.values.contains(newStatus)) {
      throw ArgumentError('Status konsumsi tidak valid: $newStatus');
    }

    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final medRows = await txn.query(
        'medicines',
        where: 'id = ?',
        whereArgs: [medicineId],
        limit: 1,
      );
      if (medRows.isEmpty) {
        throw StateError('Obat tidak ditemukan.');
      }
      final medicine = Medicine.fromMap(medRows.first);

      final logRows = await txn.query(
        'consumption_logs',
        where: 'schedule_id = ? AND log_date = ? AND log_type = ?',
        whereArgs: [scheduleId, logDate, LogTypes.konsumsi],
        limit: 1,
      );

      final ConsumptionLog? existingLog =
          logRows.isEmpty ? null : ConsumptionLog.fromMap(logRows.first);
      final String previousStatus =
          existingLog?.status ?? ConsumptionStatuses.belumDiminum;

      if (previousStatus == newStatus) {
        return;
      }

      if (newStatus == ConsumptionStatuses.sudahDiminum) {
        if (medicine.stock < medicine.dose) {
          throw InsufficientStockException(
            'Stok ${medicine.name} tidak mencukupi '
            '(tersisa ${Medicine.formatQuantity(medicine.stock)} ${medicine.unitLabel}, '
            'butuh ${Medicine.formatQuantity(medicine.dose)} ${medicine.unitLabel}).',
          );
        }

        final updatedStock = medicine.stock - medicine.dose;
        await txn.update(
          'medicines',
          {'stock': updatedStock},
          where: 'id = ?',
          whereArgs: [medicineId],
        );

        if (existingLog == null) {
          final log = ConsumptionLog(
            medicineId: medicineId,
            scheduleId: scheduleId,
            logType: LogTypes.konsumsi,
            status: ConsumptionStatuses.sudahDiminum,
            amount: medicine.dose,
            logDate: logDate,
            logTime: logTime,
          );
          await txn.insert('consumption_logs', log.toMap());
        } else {
          await txn.update(
            'consumption_logs',
            {
              'status': ConsumptionStatuses.sudahDiminum,
              'amount': medicine.dose,
              'log_time': logTime,
            },
            where: 'id = ?',
            whereArgs: [existingLog.id],
          );
        }
      } else if (newStatus == ConsumptionStatuses.terlewat) {
        if (previousStatus == ConsumptionStatuses.sudahDiminum &&
            existingLog != null) {
          final refundAmount =
              existingLog.amount > 0 ? existingLog.amount : medicine.dose;
          await txn.update(
            'medicines',
            {'stock': medicine.stock + refundAmount},
            where: 'id = ?',
            whereArgs: [medicineId],
          );
          await txn.update(
            'consumption_logs',
            {
              'status': ConsumptionStatuses.terlewat,
              'amount': 0.0,
              'log_time': logTime,
            },
            where: 'id = ?',
            whereArgs: [existingLog.id],
          );
        } else if (existingLog == null) {
          final log = ConsumptionLog(
            medicineId: medicineId,
            scheduleId: scheduleId,
            logType: LogTypes.konsumsi,
            status: ConsumptionStatuses.terlewat,
            amount: 0.0,
            logDate: logDate,
            logTime: logTime,
          );
          await txn.insert('consumption_logs', log.toMap());
        } else {
          await txn.update(
            'consumption_logs',
            {
              'status': ConsumptionStatuses.terlewat,
              'amount': 0.0,
              'log_time': logTime,
            },
            where: 'id = ?',
            whereArgs: [existingLog.id],
          );
        }
      } else if (newStatus == ConsumptionStatuses.belumDiminum) {
        if (existingLog != null) {
          if (previousStatus == ConsumptionStatuses.sudahDiminum) {
            final refundAmount =
                existingLog.amount > 0 ? existingLog.amount : medicine.dose;
            await txn.update(
              'medicines',
              {'stock': medicine.stock + refundAmount},
              where: 'id = ?',
              whereArgs: [medicineId],
            );
          }
          await txn.delete(
            'consumption_logs',
            where: 'id = ?',
            whereArgs: [existingLog.id],
          );
        }
      }
    });
  }

  Future<List<ConsumptionLog>> getLogs({
    String? startDate,
    String? endDate,
  }) async {
    final db = await _dbHelper.database;

    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    if (startDate != null) {
      whereClauses.add('l.log_date >= ?');
      whereArgs.add(startDate);
    }
    if (endDate != null) {
      whereClauses.add('l.log_date <= ?');
      whereArgs.add(endDate);
    }

    final whereSql =
        whereClauses.isEmpty ? '' : 'WHERE ${whereClauses.join(' AND ')}';

    final rows = await db.rawQuery(
      '''
      SELECT
        l.*,
        m.name AS medicine_name,
        m.drug_category AS drug_category,
        m.category AS medicine_category
      FROM consumption_logs l
      INNER JOIN medicines m ON m.id = l.medicine_id
      $whereSql
      ORDER BY l.log_date DESC, l.log_time DESC, l.id DESC
      ''',
      whereArgs,
    );

    return rows.map(ConsumptionLog.fromMap).toList();
  }

  Future<Map<String, int>> getTakenCountsByDate({
    required String startDate,
    required String endDate,
  }) async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      '''
      SELECT log_date, COUNT(*) AS taken_count
      FROM consumption_logs
      WHERE log_type = ?
        AND status = ?
        AND log_date >= ?
        AND log_date <= ?
      GROUP BY log_date
      ''',
      [
        LogTypes.konsumsi,
        ConsumptionStatuses.sudahDiminum,
        startDate,
        endDate,
      ],
    );

    final map = <String, int>{};
    for (final row in rows) {
      map[row['log_date'] as String] = (row['taken_count'] as num).toInt();
    }
    return map;
  }
}
