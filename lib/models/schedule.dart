import 'medicine.dart';

class ConsumptionStatuses {
  static const String belumDiminum = 'Belum Diminum';
  static const String sudahDiminum = 'Sudah Diminum';
  static const String terlewat = 'Terlewat';

  static const List<String> values = [
    belumDiminum,
    sudahDiminum,
    terlewat,
  ];

  static const List<String> filterValues = [
    'Semua',
    belumDiminum,
    sudahDiminum,
    terlewat,
  ];
}

class Schedule {
  final int? id; // Also used as local notification ID
  final int medicineId;
  final String time; // HH:mm
  final bool reminderEnabled;

  const Schedule({
    this.id,
    required this.medicineId,
    required this.time,
    this.reminderEnabled = true,
  });

  Schedule copyWith({
    int? id,
    int? medicineId,
    String? time,
    bool? reminderEnabled,
  }) {
    return Schedule(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      time: time ?? this.time,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'medicine_id': medicineId,
      'time': time,
      'reminder_enabled': reminderEnabled ? 1 : 0,
    };
  }

  factory Schedule.fromMap(Map<String, dynamic> map) {
    return Schedule(
      id: map['id'] as int?,
      medicineId: map['medicine_id'] as int,
      time: map['time'] as String,
      reminderEnabled: (map['reminder_enabled'] as int) == 1,
    );
  }
}

class DailyScheduleItem {
  final Schedule schedule;
  final Medicine medicine;
  final String status;
  final int? logId;

  const DailyScheduleItem({
    required this.schedule,
    required this.medicine,
    required this.status,
    this.logId,
  });
}
