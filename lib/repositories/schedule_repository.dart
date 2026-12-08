import '../database/database_helper.dart';
import '../models/consumption_log.dart';
import '../models/medicine.dart';
import '../models/schedule.dart';

class ScheduleRepository {
  final DatabaseHelper _dbHelper;

  ScheduleRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<Schedule>> getSchedulesForMedicine(int medicineId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'schedules',
      where: 'medicine_id = ?',
      whereArgs: [medicineId],
      orderBy: 'time ASC',
    );
    return rows.map(Schedule.fromMap).toList();
  }

  Future<List<Schedule>> getAllSchedules() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'schedules',
      orderBy: 'time ASC',
    );
    return rows.map(Schedule.fromMap).toList();
  }

  Future<int> countTotalSchedules() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) AS cnt FROM schedules');
    return (result.first['cnt'] as num?)?.toInt() ?? 0;
  }

  Future<List<({Schedule schedule, Medicine medicine})>>
      getAllActiveRemindersWithMedicine() async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT
        s.id AS s_id,
        s.medicine_id AS s_medicine_id,
        s.time AS s_time,
        s.reminder_enabled AS s_reminder_enabled,
        m.id AS m_id,
        m.name AS m_name,
        m.drug_category AS m_drug_category,
        m.category AS m_category,
        m.usage_rule AS m_usage_rule,
        m.dose AS m_dose,
        m.stock AS m_stock,
        m.min_stock AS m_min_stock,
        m.expiry_date AS m_expiry_date
      FROM schedules s
      INNER JOIN medicines m ON m.id = s.medicine_id
      WHERE s.reminder_enabled = 1
      ORDER BY s.time ASC
    ''');

    return rows.map((row) {
      final schedule = Schedule(
        id: row['s_id'] as int,
        medicineId: row['s_medicine_id'] as int,
        time: row['s_time'] as String,
        reminderEnabled: (row['s_reminder_enabled'] as int) == 1,
      );
      final medicine = Medicine(
        id: row['m_id'] as int,
        name: row['m_name'] as String,
        drugCategory: row['m_drug_category'] as String,
        category: row['m_category'] as String,
        usageRule: row['m_usage_rule'] as String,
        dose: (row['m_dose'] as num).toDouble(),
        stock: (row['m_stock'] as num).toDouble(),
        minStock: (row['m_min_stock'] as num).toDouble(),
        expiryDate: row['m_expiry_date'] as String,
      );
      return (schedule: schedule, medicine: medicine);
    }).toList();
  }

  Future<List<DailyScheduleItem>> getDailySchedules(String dateStr) async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      '''
      SELECT
        s.id AS s_id,
        s.medicine_id AS s_medicine_id,
        s.time AS s_time,
        s.reminder_enabled AS s_reminder_enabled,
        m.id AS m_id,
        m.name AS m_name,
        m.drug_category AS m_drug_category,
        m.category AS m_category,
        m.usage_rule AS m_usage_rule,
        m.dose AS m_dose,
        m.stock AS m_stock,
        m.min_stock AS m_min_stock,
        m.expiry_date AS m_expiry_date,
        l.id AS l_id,
        l.status AS l_status
      FROM schedules s
      INNER JOIN medicines m ON m.id = s.medicine_id
      LEFT JOIN consumption_logs l
        ON l.schedule_id = s.id
       AND l.log_date = ?
       AND l.log_type = ?
      ORDER BY s.time ASC, m.name COLLATE NOCASE ASC
      ''',
      [dateStr, LogTypes.konsumsi],
    );

    return rows.map((row) {
      final schedule = Schedule(
        id: row['s_id'] as int,
        medicineId: row['s_medicine_id'] as int,
        time: row['s_time'] as String,
        reminderEnabled: (row['s_reminder_enabled'] as int) == 1,
      );
      final medicine = Medicine(
        id: row['m_id'] as int,
        name: row['m_name'] as String,
        drugCategory: row['m_drug_category'] as String,
        category: row['m_category'] as String,
        usageRule: row['m_usage_rule'] as String,
        dose: (row['m_dose'] as num).toDouble(),
        stock: (row['m_stock'] as num).toDouble(),
        minStock: (row['m_min_stock'] as num).toDouble(),
        expiryDate: row['m_expiry_date'] as String,
      );
      final status =
          (row['l_status'] as String?) ?? ConsumptionStatuses.belumDiminum;

      return DailyScheduleItem(
        schedule: schedule,
        medicine: medicine,
        status: status,
        logId: row['l_id'] as int?,
      );
    }).toList();
  }

  Future<void> deleteSchedule(int scheduleId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'schedules',
      where: 'id = ?',
      whereArgs: [scheduleId],
    );
  }
}
