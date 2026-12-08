import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/medicine.dart';
import '../models/schedule.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  static const String _channelId = 'medsync_daily_reminder_channel';
  static const String _channelName = 'Pengingat Jadwal Obat MedSync';
  static const String _channelDescription =
      'Notifikasi pengingat harian untuk jadwal minum obat pada aplikasi MedSync';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  final bool _isTestNoop;

  NotificationService._internal() : _isTestNoop = false;

  NotificationService.noop() : _isTestNoop = true;

  Future<void> initialize({
    void Function(NotificationResponse response)? onNotificationTap,
  }) async {
    if (_isTestNoop || _initialized) return;

    tz_data.initializeTimeZones();
    _configureLocalTimeZone();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: onNotificationTap,
    );

    _initialized = true;
  }

  void _configureLocalTimeZone() {
    final localOffset = DateTime.now().timeZoneOffset;

    if (localOffset == const Duration(hours: 7)) {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      return;
    }
    if (localOffset == const Duration(hours: 8)) {
      tz.setLocalLocation(tz.getLocation('Asia/Makassar'));
      return;
    }
    if (localOffset == const Duration(hours: 9)) {
      tz.setLocalLocation(tz.getLocation('Asia/Jayapura'));
      return;
    }

    final nowUtc = DateTime.now().toUtc();
    for (final entry in tz.timeZoneDatabase.locations.entries) {
      final location = entry.value;
      final tzNow = tz.TZDateTime.from(nowUtc, location);
      if (tzNow.timeZoneOffset == localOffset) {
        tz.setLocalLocation(location);
        return;
      }
    }
  }

  Future<bool> requestPermissionsIfNeeded() async {
    if (_isTestNoop) return true;
    await initialize();

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }

    final androidImplementation =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation == null) return true;

    final granted =
        await androidImplementation.requestNotificationsPermission();
    try {
      await androidImplementation.requestExactAlarmsPermission();
    } catch (_) {
      // Fallback to inexact scheduling when exact alarms are restricted.
    }
    return granted ?? true;
  }

  Future<void> scheduleDailyReminder({
    required Schedule schedule,
    required Medicine medicine,
  }) async {
    if (_isTestNoop) return;
    final notificationId = schedule.id;
    if (notificationId == null) return;

    await initialize();
    await cancelReminder(notificationId);

    if (!schedule.reminderEnabled) return;

    final parts = schedule.time.split(':');
    if (parts.length != 2) return;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return;

    final scheduledDate = _nextInstanceOfTime(hour, minute);

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
    const details = NotificationDetails(android: androidDetails);

    // Content strictly restricted to medicine name, dose, and usage rule (NFR-05).
    final title = 'Pengingat Minum Obat: ${medicine.name}';
    final body =
        'Dosis ${Medicine.formatQuantity(medicine.dose)} ${medicine.unitLabel} • ${medicine.usageRule}';

    try {
      await _plugin.zonedSchedule(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: '${medicine.id}:$notificationId',
      );
    } catch (_) {
      await _plugin.zonedSchedule(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: '${medicine.id}:$notificationId',
      );
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> cancelReminder(int scheduleId) async {
    if (_isTestNoop) return;
    await initialize();
    await _plugin.cancel(id: scheduleId);
  }

  Future<void> cancelMultipleReminders(Iterable<int> scheduleIds) async {
    if (_isTestNoop) return;
    for (final id in scheduleIds) {
      await cancelReminder(id);
    }
  }

  Future<void> rescheduleAllActive(
    List<({Schedule schedule, Medicine medicine})> activeReminders,
  ) async {
    if (_isTestNoop) return;
    await initialize();
    for (final item in activeReminders) {
      await scheduleDailyReminder(
        schedule: item.schedule,
        medicine: item.medicine,
      );
    }
  }
}
