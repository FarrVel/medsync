import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/consumption_log.dart';
import '../models/schedule.dart';
import '../repositories/log_repository.dart';
import '../repositories/schedule_repository.dart';
import '../services/notification_service.dart';

class DailyCompliancePoint {
  final String date; // yyyy-MM-dd
  final String shortLabel; // e.g. Sen, Sel / dd/MM
  final int takenCount;
  final int totalSchedules;

  const DailyCompliancePoint({
    required this.date,
    required this.shortLabel,
    required this.takenCount,
    required this.totalSchedules,
  });

  double get percentage {
    if (totalSchedules <= 0) return 0.0;
    final pct = (takenCount / totalSchedules) * 100.0;
    return pct > 100.0 ? 100.0 : pct;
  }
}

class ScheduleProvider extends ChangeNotifier {
  final ScheduleRepository _scheduleRepository;
  final LogRepository _logRepository;
  final NotificationService _notificationService;

  List<DailyScheduleItem> _dailySchedules = [];
  List<ConsumptionLog> _historyLogs = [];
  List<DailyCompliancePoint> _weeklyCompliance = [];
  String _scheduleStatusFilter = 'Semua';
  bool _isWeeklyPeriod = true;
  bool _isLoading = false;

  ScheduleProvider({
    ScheduleRepository? scheduleRepository,
    LogRepository? logRepository,
    NotificationService? notificationService,
  })  : _scheduleRepository = scheduleRepository ?? ScheduleRepository(),
        _logRepository = logRepository ?? LogRepository(),
        _notificationService =
            notificationService ?? NotificationService.instance;

  List<DailyScheduleItem> get dailySchedules =>
      List.unmodifiable(_dailySchedules);
  List<ConsumptionLog> get historyLogs => List.unmodifiable(_historyLogs);
  List<DailyCompliancePoint> get weeklyCompliance =>
      List.unmodifiable(_weeklyCompliance);
  String get scheduleStatusFilter => _scheduleStatusFilter;
  bool get isWeeklyPeriod => _isWeeklyPeriod;
  bool get isLoading => _isLoading;

  List<DailyScheduleItem> get filteredDailySchedules {
    if (_scheduleStatusFilter == 'Semua') {
      return _dailySchedules;
    }
    return _dailySchedules
        .where((item) => item.status == _scheduleStatusFilter)
        .toList();
  }

  int get totalTodaySchedules => _dailySchedules.length;

  int get takenTodaySchedules => _dailySchedules
      .where((item) => item.status == ConsumptionStatuses.sudahDiminum)
      .length;

  int get skippedTodaySchedules => _dailySchedules
      .where((item) => item.status == ConsumptionStatuses.terlewat)
      .length;

  int get pendingTodaySchedules => _dailySchedules
      .where((item) => item.status == ConsumptionStatuses.belumDiminum)
      .length;

  double get todayCompliancePercentage {
    if (totalTodaySchedules == 0) return 0.0;
    return (takenTodaySchedules / totalTodaySchedules) * 100.0;
  }

  double get periodCompliancePercentage {
    if (!_isWeeklyPeriod) {
      return todayCompliancePercentage;
    }
    if (_weeklyCompliance.isEmpty) return 0.0;
    var totalTaken = 0;
    var totalScheduled = 0;
    for (final point in _weeklyCompliance) {
      totalTaken += point.takenCount;
      totalScheduled += point.totalSchedules;
    }
    if (totalScheduled == 0) return 0.0;
    final pct = (totalTaken / totalScheduled) * 100.0;
    return pct > 100.0 ? 100.0 : pct;
  }

  void setScheduleStatusFilter(String filter) {
    if (_scheduleStatusFilter == filter) return;
    _scheduleStatusFilter = filter;
    notifyListeners();
  }

  Future<void> setHistoryPeriod({required bool weekly}) async {
    if (_isWeeklyPeriod == weekly) return;
    _isWeeklyPeriod = weekly;
    await loadHistoryAndStats();
  }

  Future<void> initializeAndRescheduleActive([DateTime? referenceDate]) async {
    await refreshAll(referenceDate);
    final activeReminders =
        await _scheduleRepository.getAllActiveRemindersWithMedicine();
    await _notificationService.rescheduleAllActive(activeReminders);
  }

  Future<void> refreshAll([DateTime? referenceDate]) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _loadDailySchedulesInternal(referenceDate);
      await _loadHistoryAndStatsInternal(referenceDate);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadHistoryAndStats([DateTime? referenceDate]) async {
    await _loadHistoryAndStatsInternal(referenceDate);
    notifyListeners();
  }

  Future<void> _loadDailySchedulesInternal([DateTime? referenceDate]) async {
    final now = referenceDate ?? DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    _dailySchedules = await _scheduleRepository.getDailySchedules(todayStr);
  }

  Future<void> _loadHistoryAndStatsInternal([DateTime? referenceDate]) async {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayStr = DateFormat('yyyy-MM-dd').format(today);
    final sevenDaysAgo = today.subtract(const Duration(days: 6));
    final sevenDaysAgoStr = DateFormat('yyyy-MM-dd').format(sevenDaysAgo);

    if (_isWeeklyPeriod) {
      _historyLogs = await _logRepository.getLogs(
        startDate: sevenDaysAgoStr,
        endDate: todayStr,
      );
    } else {
      _historyLogs = await _logRepository.getLogs(
        startDate: todayStr,
        endDate: todayStr,
      );
    }

    final totalSchedules = await _scheduleRepository.countTotalSchedules();
    final takenByDate = await _logRepository.getTakenCountsByDate(
      startDate: sevenDaysAgoStr,
      endDate: todayStr,
    );

    const weekdayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final points = <DailyCompliancePoint>[];
    for (var i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final dayName = weekdayLabels[date.weekday - 1];
      points.add(
        DailyCompliancePoint(
          date: dateStr,
          shortLabel: dayName,
          takenCount: takenByDate[dateStr] ?? 0,
          totalSchedules: totalSchedules,
        ),
      );
    }
    _weeklyCompliance = points;
  }

  Future<void> updateConsumptionStatus({
    required int medicineId,
    required int scheduleId,
    required String newStatus,
    DateTime? timestamp,
  }) async {
    final now = timestamp ?? DateTime.now();
    final logDate = DateFormat('yyyy-MM-dd').format(now);
    final logTime = DateFormat('HH:mm').format(now);

    await _logRepository.updateScheduleConsumptionStatus(
      medicineId: medicineId,
      scheduleId: scheduleId,
      newStatus: newStatus,
      logDate: logDate,
      logTime: logTime,
    );

    await refreshAll(now);
  }

  Future<void> deleteSingleSchedule(
    int scheduleId, [
    DateTime? referenceDate,
  ]) async {
    await _notificationService.cancelReminder(scheduleId);
    await _scheduleRepository.deleteSchedule(scheduleId);
    await refreshAll(referenceDate);
  }
}
