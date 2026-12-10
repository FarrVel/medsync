import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/medicine.dart';
import '../models/schedule.dart';
import '../providers/medicine_provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/drug_category_badge.dart';

class EditableScheduleDraft {
  final int? id;
  String time;
  bool reminderEnabled;

  EditableScheduleDraft({
    this.id,
    required this.time,
    this.reminderEnabled = true,
  });
}

class AddMedicinePage extends StatefulWidget {
  const AddMedicinePage({super.key});

  @override
  State<AddMedicinePage> createState() => _AddMedicinePageState();
}

class _AddMedicinePageState extends State<AddMedicinePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  final _stockController = TextEditingController();
  final _minStockController = TextEditingController();

  String? _selectedDrugCategory;
  String? _selectedCategory = DosageForms.tablet;
  String? _selectedUsageRule = UsageRules.sesudahMakan;
  DateTime? _selectedExpiryDate;
  final List<EditableScheduleDraft> _schedules = [];

  String? _drugCategoryError;
  String? _expiryDateError;
  String? _schedulesError;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(
    ThemeData theme, {
    String? hintText,
    String? errorText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: 14,
        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
      ),
      errorText: errorText,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: theme.colorScheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: theme.colorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: MedSyncColors.tealPrimary,
          width: 1.6,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: theme.colorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: theme.colorScheme.error, width: 1.6),
      ),
    );
  }

  Widget _fieldLabel(ThemeData theme, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiryDate ?? today.add(const Duration(days: 180)),
      firstDate: today,
      lastDate: DateTime(today.year + 15, 12, 31),
      helpText: 'Pilih Tanggal Kedaluwarsa',
    );
    if (picked != null) {
      setState(() {
        _selectedExpiryDate = picked;
        _expiryDateError = null;
      });
    }
  }

  Future<void> _addScheduleTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
      helpText: 'Pilih Jam Minum Obat',
    );
    if (picked == null) return;

    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';

    if (_schedules.any((s) => s.time == formatted)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jam jadwal $formatted sudah ditambahkan.')),
      );
      return;
    }

    setState(() {
      _schedules.add(EditableScheduleDraft(time: formatted));
      _schedules.sort((a, b) => a.time.compareTo(b.time));
      _schedulesError = null;
    });
  }

  Future<void> _editScheduleTime(int index) async {
    final currentParts = _schedules[index].time.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(currentParts[0]) ?? 8,
      minute: int.tryParse(currentParts[1]) ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: 'Ubah Jam Minum Obat',
    );
    if (picked == null) return;

    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';

    final duplicate = _schedules.asMap().entries.any(
          (e) => e.key != index && e.value.time == formatted,
        );
    if (duplicate) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jam jadwal $formatted sudah ada.')),
      );
      return;
    }

    setState(() {
      _schedules[index].time = formatted;
      _schedules.sort((a, b) => a.time.compareTo(b.time));
    });
  }

  bool _validateExtraFields() {
    var isValid = true;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    setState(() {
      if (_selectedDrugCategory == null) {
        _drugCategoryError = 'Golongan obat wajib dipilih.';
        isValid = false;
      } else {
        _drugCategoryError = null;
      }

      if (_selectedExpiryDate == null) {
        _expiryDateError = 'Tanggal kedaluwarsa wajib dipilih.';
        isValid = false;
      } else {
        final normalizedExpiry = DateTime(
          _selectedExpiryDate!.year,
          _selectedExpiryDate!.month,
          _selectedExpiryDate!.day,
        );
        if (normalizedExpiry.isBefore(today)) {
          _expiryDateError =
              'Tanggal kedaluwarsa tidak boleh sebelum hari ini.';
          isValid = false;
        } else {
          _expiryDateError = null;
        }
      }

      if (_schedules.isEmpty) {
        _schedulesError = 'Tambahkan minimal satu jam jadwal minum obat.';
        isValid = false;
      } else {
        _schedulesError = null;
      }
    });

    return isValid;
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final extraValid = _validateExtraFields();
    if (!formValid || !extraValid) return;

    setState(() => _isSaving = true);

    try {
      final medicine = Medicine(
        name: _nameController.text.trim(),
        drugCategory: _selectedDrugCategory!,
        category: _selectedCategory!,
        usageRule: _selectedUsageRule!,
        dose: double.parse(_doseController.text.trim().replaceAll(',', '.')),
        stock: double.parse(_stockController.text.trim().replaceAll(',', '.')),
        minStock:
            double.parse(_minStockController.text.trim().replaceAll(',', '.')),
        expiryDate: DateFormat('yyyy-MM-dd').format(_selectedExpiryDate!),
      );

      final schedules = _schedules
          .map(
            (draft) => Schedule(
              medicineId: 0,
              time: draft.time,
              reminderEnabled: draft.reminderEnabled,
            ),
          )
          .toList();

      final medicineProvider = context.read<MedicineProvider>();
      final scheduleProvider = context.read<ScheduleProvider>();

      final permissionGranted = await medicineProvider.addMedicineWithSchedules(
        medicine: medicine,
        schedules: schedules,
      );
      await scheduleProvider.refreshAll();

      if (!mounted) return;
      if (!permissionGranted && schedules.any((s) => s.reminderEnabled)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Obat tersimpan, tetapi pengingat tidak aktif karena izin notifikasi ditolak.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Obat "${medicine.name}" berhasil disimpan.'),
          ),
        );
      }
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan obat: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final categoryCards = [
      (label: 'Bebas', value: DrugCategories.bebas),
      (label: 'Terbatas', value: DrugCategories.bebasTerbatas),
      (label: 'Keras', value: DrugCategories.keras),
    ];

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              // Header
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Tambah Obat & Jadwal',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              _fieldLabel(theme, 'Nama Obat *'),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(fontSize: 14),
                decoration: _fieldDecoration(
                  theme,
                  hintText: 'Contoh: Paracetamol 500mg',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama obat wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _fieldLabel(theme, 'Golongan Obat *'),
              Row(
                children: List.generate(categoryCards.length, (idx) {
                  final cat = categoryCards[idx];
                  final isSelected = _selectedDrugCategory == cat.value;
                  final selectedBg = isDark
                      ? const Color(0xFF153C38)
                      : const Color(0xFFE3F7F4);

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: idx == 0 ? 0 : 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          setState(() {
                            _selectedDrugCategory =
                                isSelected ? null : cat.value;
                            if (_selectedDrugCategory != null) {
                              _drugCategoryError = null;
                            }
                          });
                        },
                        child: Container(
                          height: 80,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? selectedBg
                                : theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? MedSyncColors.tealPrimary
                                  : theme.colorScheme.outlineVariant,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              DrugCategoryBadge(
                                drugCategory: cat.value,
                                size: 24,
                                showBorder: false,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                cat.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              if (_drugCategoryError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _drugCategoryError!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel(theme, 'Kategori Sediaan *'),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          isExpanded: true,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Plus Jakarta Sans',
                            color: theme.colorScheme.onSurface,
                          ),
                          decoration: _fieldDecoration(theme),
                          items: DosageForms.values
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedCategory = val),
                          validator: (val) =>
                              val == null ? 'Pilih kategori.' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel(theme, 'Aturan Pakai *'),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedUsageRule,
                          isExpanded: true,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Plus Jakarta Sans',
                            color: theme.colorScheme.onSurface,
                          ),
                          decoration: _fieldDecoration(theme),
                          items: UsageRules.values
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedUsageRule = val),
                          validator: (val) =>
                              val == null ? 'Pilih aturan.' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _fieldLabel(theme, 'Dosis per Konsumsi *'),
              TextFormField(
                controller: _doseController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 14),
                decoration: _fieldDecoration(
                  theme,
                  hintText: 'Contoh: 1 atau 5',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Dosis per konsumsi wajib diisi.';
                  }
                  final parsed =
                      double.tryParse(value.trim().replaceAll(',', '.'));
                  if (parsed == null) {
                    return 'Dosis harus berupa angka yang valid.';
                  }
                  if (parsed <= 0) {
                    return 'Dosis harus lebih dari 0.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel(theme, 'Stok Saat Ini *'),
                        TextFormField(
                          controller: _stockController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(fontSize: 14),
                          decoration: _fieldDecoration(
                            theme,
                            hintText: 'Contoh: 10',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Stok wajib diisi.';
                            }
                            final parsed = double.tryParse(
                              value.trim().replaceAll(',', '.'),
                            );
                            if (parsed == null) {
                              return 'Harus berupa angka.';
                            }
                            if (parsed < 0) {
                              return 'Tidak boleh negatif.';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel(theme, 'Batas Minimum *'),
                        TextFormField(
                          controller: _minStockController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(fontSize: 14),
                          decoration: _fieldDecoration(
                            theme,
                            hintText: 'Contoh: 3',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Batas minimum wajib diisi.';
                            }
                            final parsed = double.tryParse(
                              value.trim().replaceAll(',', '.'),
                            );
                            if (parsed == null) {
                              return 'Harus berupa angka.';
                            }
                            if (parsed < 0) {
                              return 'Tidak boleh negatif.';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _fieldLabel(theme, 'Tanggal Kedaluwarsa *'),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _pickExpiryDate,
                child: InputDecorator(
                  decoration: _fieldDecoration(
                    theme,
                    errorText: _expiryDateError,
                    suffixIcon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                    ),
                  ),
                  child: Text(
                    _selectedExpiryDate == null
                        ? 'hh/bb/tttt'
                        : DateFormat('dd MMM yyyy')
                            .format(_selectedExpiryDate!),
                    style: TextStyle(
                      fontSize: 14,
                      color: _selectedExpiryDate == null
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Jadwal Jam Minum Harian *',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MedSyncColors.limeAccent,
                        foregroundColor: MedSyncColors.onLimeAccent,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _addScheduleTime,
                      child: const Text(
                        '+ Tambah Jam',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_schedulesError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _schedulesError!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 10),

              if (_schedules.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Text(
                    'Belum ada jam minum obat. Tekan "+ Tambah Jam" untuk menambahkan jadwal harian.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ...List.generate(_schedules.length, (index) {
                  final item = _schedules[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _editScheduleTime(index),
                          child: Container(
                            height: 44,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: MedSyncColors.cyanTime,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              item.time,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: MedSyncColors.onTealPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.reminderEnabled
                                ? 'Pengingat notifikasi aktif'
                                : 'Pengingat nonaktif',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Checkbox(
                          value: item.reminderEnabled,
                          activeColor: MedSyncColors.tealPrimary,
                          checkColor: MedSyncColors.onTealPrimary,
                          onChanged: (val) {
                            setState(() {
                              item.reminderEnabled = val ?? true;
                            });
                          },
                        ),
                        IconButton(
                          tooltip: 'Hapus jam ${item.time}',
                          icon: Icon(
                            Icons.close_rounded,
                            color: theme.colorScheme.error,
                          ),
                          onPressed: () {
                            setState(() => _schedules.removeAt(index));
                          },
                        ),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 22),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MedSyncColors.tealPrimary,
                    foregroundColor: MedSyncColors.onTealPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _isSaving ? null : _submit,
                  child: Text(
                    _isSaving ? 'Menyimpan...' : 'Simpan Obat & Jadwal',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
