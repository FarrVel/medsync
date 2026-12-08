class DrugCategories {
  static const String bebas = 'Obat Bebas';
  static const String bebasTerbatas = 'Obat Bebas Terbatas';
  static const String keras = 'Obat Keras';

  static const List<String> values = [bebas, bebasTerbatas, keras];
}

class DosageForms {
  static const String tablet = 'Tablet';
  static const String kapsul = 'Kapsul';
  static const String sirup = 'Sirup';
  static const String obatLuar = 'Obat Luar';

  static const List<String> values = [tablet, kapsul, sirup, obatLuar];
}

class UsageRules {
  static const String sebelumMakan = 'Sebelum makan';
  static const String sesudahMakan = 'Sesudah makan';
  static const String saatMakan = 'Saat makan';

  static const List<String> values = [sebelumMakan, sesudahMakan, saatMakan];
}

class StockStatuses {
  static const String aman = 'Aman';
  static const String menipis = 'Menipis';
  static const String habis = 'Habis';

  static const List<String> filterValues = ['Semua', aman, menipis, habis];
}

class Medicine {
  final int? id;
  final String name;
  final String drugCategory;
  final String category;
  final String usageRule;
  final double dose;
  final double stock;
  final double minStock;
  final String expiryDate; // yyyy-MM-dd

  const Medicine({
    this.id,
    required this.name,
    required this.drugCategory,
    required this.category,
    required this.usageRule,
    required this.dose,
    required this.stock,
    required this.minStock,
    required this.expiryDate,
  });

  String get stockStatus {
    if (stock <= 0) return StockStatuses.habis;
    if (stock <= minStock) return StockStatuses.menipis;
    return StockStatuses.aman;
  }

  String get unitLabel {
    switch (category) {
      case DosageForms.tablet:
        return 'tablet';
      case DosageForms.kapsul:
        return 'kapsul';
      case DosageForms.sirup:
        return 'ml';
      case DosageForms.obatLuar:
        return 'unit';
      default:
        return 'dosis';
    }
  }

  DateTime? get parsedExpiryDate => DateTime.tryParse(expiryDate);

  int daysUntilExpiry([DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = parsedExpiryDate;
    if (expiry == null) return 9999;
    final normalizedExpiry = DateTime(expiry.year, expiry.month, expiry.day);
    return normalizedExpiry.difference(today).inDays;
  }

  bool isExpired([DateTime? referenceDate]) =>
      daysUntilExpiry(referenceDate) < 0;

  bool isNearExpiry([DateTime? referenceDate]) {
    final days = daysUntilExpiry(referenceDate);
    return days >= 0 && days <= 30;
  }

  bool needsExpiryAlert([DateTime? referenceDate]) =>
      daysUntilExpiry(referenceDate) <= 30;

  bool get needsStockAlert => stock <= minStock;

  static String formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  Medicine copyWith({
    int? id,
    String? name,
    String? drugCategory,
    String? category,
    String? usageRule,
    double? dose,
    double? stock,
    double? minStock,
    String? expiryDate,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      drugCategory: drugCategory ?? this.drugCategory,
      category: category ?? this.category,
      usageRule: usageRule ?? this.usageRule,
      dose: dose ?? this.dose,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name.trim(),
      'drug_category': drugCategory,
      'category': category,
      'usage_rule': usageRule,
      'dose': dose,
      'stock': stock,
      'min_stock': minStock,
      'expiry_date': expiryDate,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'] as int?,
      name: map['name'] as String,
      drugCategory: map['drug_category'] as String,
      category: map['category'] as String,
      usageRule: map['usage_rule'] as String,
      dose: (map['dose'] as num).toDouble(),
      stock: (map['stock'] as num).toDouble(),
      minStock: (map['min_stock'] as num).toDouble(),
      expiryDate: map['expiry_date'] as String,
    );
  }
}
