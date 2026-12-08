class LogTypes {
  static const String konsumsi = 'Konsumsi';
  static const String restock = 'Restock';
}

class ConsumptionLog {
  final int? id;
  final int medicineId;
  final int? scheduleId; // null for Restock or if schedule was deleted
  final String logType; // Konsumsi / Restock
  final String status; // Sudah Diminum / Terlewat / '' for Restock
  final double amount;
  final String logDate; // yyyy-MM-dd
  final String logTime; // HH:mm
  final String? medicineName;
  final String? drugCategory;
  final String? medicineCategory;

  const ConsumptionLog({
    this.id,
    required this.medicineId,
    this.scheduleId,
    required this.logType,
    required this.status,
    required this.amount,
    required this.logDate,
    required this.logTime,
    this.medicineName,
    this.drugCategory,
    this.medicineCategory,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'medicine_id': medicineId,
      'schedule_id': scheduleId,
      'log_type': logType,
      'status': status,
      'amount': amount,
      'log_date': logDate,
      'log_time': logTime,
    };
  }

  factory ConsumptionLog.fromMap(Map<String, dynamic> map) {
    return ConsumptionLog(
      id: map['id'] as int?,
      medicineId: map['medicine_id'] as int,
      scheduleId: map['schedule_id'] as int?,
      logType: map['log_type'] as String,
      status: (map['status'] as String?) ?? '',
      amount: (map['amount'] as num).toDouble(),
      logDate: map['log_date'] as String,
      logTime: map['log_time'] as String,
      medicineName: map['medicine_name'] as String?,
      drugCategory: map['drug_category'] as String?,
      medicineCategory: map['medicine_category'] as String?,
    );
  }
}
