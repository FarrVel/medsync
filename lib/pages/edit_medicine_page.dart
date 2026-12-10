import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/medicine.dart';
import '../models/schedule.dart';
import '../providers/medicine_provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/drug_category_badge.dart';
import 'add_medicine_page.dart';

class EditMedicinePage extends StatefulWidget {
  final Medicine medicine;

  const EditMedicinePage({
    super.key,
    required this.medicine,
  });

  @override
  State<EditMedicinePage> createState() => _EditMedicinePageState();
}

class _EditMedicinePageState extends State<EditMedicinePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _doseController;
  late final TextEditingController _stockController;
  late final TextEditingController _minStockController;
  final _restockController = TextEditingController();

  late String _currentStockStatus;
  late double _displayStock;
  String? _selectedDrugCategory;
  String? _selectedCategory;
  String? _selectedUsageRule;
  DateTime? _selectedExpiryDate;
  final List<EditableScheduleDraft> _schedules = [];

  String? _drugCategoryError;
  String? _expiryDateError;
  String? _schedulesError;
  String? _restockError;
  bool _isLoadingSchedules = true;
  bool _isSaving = false;
  bool _isRestocking = false;

  @override
  void initState() {
    super.initState();
    final med = widget.medicine;
    _nameController = TextEditingController(text: med.name);
    _doseController =
        TextEditingController(text: Medicine.formatQuantity(med.dose));
    _stockController =
        TextEditingController(text: Medicine.formatQuantity(med.stock));
    _minStockController =
        TextEditingController(text: Medicine.formatQuantity(med.minStock));

    _displayStock = med.stock;
    _currentStockStatus = med.stockStatus;
    _selectedDrugCategory = med.drugCategory;
    _selectedCategory = med.category;
    _selectedUsageRule = med.usageRule;
    _selectedExpiryDate = DateTime.tryParse(med.expiryDate);

    _loadExistingSchedules();
  }

  Future<void> _loadExistingSchedules() async {
    final medicineId = widget.medicine.id;
    if (medicineId == null) return;
    final list =
        await context.read<MedicineProvider>().getSchedulesForMedicine(
              medicineId,
            );
    if (!mounted) return;
    setState(() {
      _schedules
        ..clear()
        ..addAll(
          list.map(
            (s) => EditableScheduleDraft(
              id: s.id,
              time: s.time,
              reminderEnabled: s.reminderEnabled,
            ),
          ),
        );
      _isLoadingSchedules = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    _restockController.dispose();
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

  Future<void> _handleQuickRestock() async {
    final raw = _restockController.text.trim().replaceAll(',', '.');
    if (raw.isEmpty) {
      setState(() => _restockError = 'Masukkan jumlah tambahan stok.');
      return;
    }
    final amount = double.tryParse(raw);
    if (amount == null || amount <= 0) {
      setState(
        () => _restockError = 'Jumlah restock harus berupa angka lebih dari 0.',
      );
      return;
    }

    setState(() {
      _restockError = null;
      _isRestocking = true;
    });

    try {
      final medicineProvider = context.read<MedicineProvider>();
      final scheduleProvider = context.read<ScheduleProvider>();

      await medicineProvider.restockMedicine(
        medicineId: widget.medicine.id!,
        addedAmount: amount,
      );
      await scheduleProvider.refreshAll();

      final updated = medicineProvider.medicines.firstWhere(
        (m) => m.id == widget.medicine.id,
        orElse: () => widget.medicine.copyWith(
          stock: _displayStock + amount,
        ),
      );

      if (!mounted) return;
      setState(() {
        _displayStock = updated.stock;
        _stockController.text = Medicine.formatQuantity(updated.stock);
        _currentStockStatus = updated.stockStatus;
        _restockController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Restock berhasil (+${Medicine.formatQuantity(amount)} ${updated.unitLabel}). '
            'Stok sekarang: ${Medicine.formatQuantity(updated.stock)} ${updated.unitLabel}.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _restockError = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isRestocking = false);
      }
    }
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = (_selectedExpiryDate != null &&
            !_selectedExpiryDate!.isBefore(today))
        ? _selectedExpiryDate!
        : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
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
      helpText: 'Tambah Jam Minum Obat',
    );
    if (picked == null) return;

    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';

    if (_schedules.any((s) => s.time == formatted)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jam jadwal $formatted sudah terdaftar.')),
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
    final parts = _schedules[index].time.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts[1]) ?? 0,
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
        SnackBar(content: Text('Jam jadwal $formatted sudah terdaftar.')),
      );
      return;
    }

    setState(() {
      _schedules[index].time = formatted;
      _schedules.sort((a, b) => a.time.compareTo(b.time));
    });
  }

  Future<void> _confirmDeleteSchedule(int index) async {
    final draft = _schedules[index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Jam Jadwal?'),
        content: Text(
          'Hapus jadwal pukul ${draft.time}? Data obat dan riwayat konsumsi sebelumnya tidak akan terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Jadwal'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => _schedules.removeAt(index));
    }
  }

  Future<void> _confirmDeleteMedicine() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Obat?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${widget.medicine.name}"?\n\n'
          'Menghapus obat ini juga akan menghapus seluruh jadwal minum, membatalkan pengingat notifikasi, dan menghapus riwayat konsumsi terkait secara permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final medicineProvider = context.read<MedicineProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();

    await medicineProvider.deleteMedicine(widget.medicine.id!);
    await scheduleProvider.refreshAll();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Obat "${widget.medicine.name}" berhasil dihapus.'),
      ),
    );
    Navigator.pop(context);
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
        _schedulesError = 'Minimal harus ada satu jam jadwal minum obat.';
        isValid = false;
      } else {
        _schedulesError = null;
      }
    });

    return isValid;
  }

  Future<void> _saveChanges() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final extraValid = _validateExtraFields();
    if (!formValid || !extraValid) return;

    setState(() => _isSaving = true);

    try {
      final updatedMedicine = Medicine(
        id: widget.medicine.id,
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

      final updatedSchedules = _schedules
          .map(
            (draft) => Schedule(
              id: draft.id,
              medicineId: widget.medicine.id!,
              time: draft.time,
              reminderEnabled: draft.reminderEnabled,
            ),
          )
          .toList();

      final medicineProvider = context.read<MedicineProvider>();
      final scheduleProvider = context.read<ScheduleProvider>();

      final permissionGranted =
          await medicineProvider.updateMedicineWithSchedules(
        medicine: updatedMedicine,
        schedules: updatedSchedules,
      );
      await scheduleProvider.refreshAll();

      if (!mounted) return;
      if (!permissionGranted &&
          updatedSchedules.any((s) => s.reminderEnabled)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Perubahan disimpan, namun pengingat tidak aktif karena izin notifikasi ditolak.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Perubahan pada "${updatedMedicine.name}" berhasil disimpan.',
            ),
          ),
        );
      }
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui data: $e'),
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

    return Scaffold(
      body: SafeArea(
        child: _isLoadingSchedules
            ? const Center(child: CircularProgressIndicator())
            : ListView(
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
                          'Edit Obat & Restock',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _confirmDeleteMedicine,
                        child: Text(
                          'Hapus',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Quick Restock Card (#696866 + white text + #D7DF23 button)
                  Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    color: const Color(0xFF696866),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Restock Cepat',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              StockStatusChip(status: _currentStockStatus),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Stok sekarang ${Medicine.formatQuantity(_displayStock)} ${widget.medicine.unitLabel}. Penambahan otomatis tercatat di riwayat.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _restockController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Jumlah tambahan',
                                    hintStyle: TextStyle(
                                      fontSize: 14,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                    filled: true,
                                    fillColor: theme.colorScheme.surface,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 13,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                    errorText: _restockError,
                                    errorStyle: const TextStyle(
                                      color: Color(0xFFFFD54F),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                height: 48,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFD7DF23),
                                    foregroundColor: const Color(0xFF262B00),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: _isRestocking
                                      ? null
                                      : _handleQuickRestock,
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text(
                                    'Restock',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel(theme, 'Nama Obat *'),
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          style: const TextStyle(fontSize: 14),
                          decoration: _fieldDecoration(theme),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama obat wajib diisi.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        _fieldLabel(theme, 'Golongan Obat *'),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedDrugCategory,
                          isExpanded: true,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Plus Jakarta Sans',
                            color: theme.colorScheme.onSurface,
                          ),
                          decoration: _fieldDecoration(
                            theme,
                            errorText: _drugCategoryError,
                          ),
                          items: DrugCategories.values
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Row(
                                    children: [
                                      DrugCategoryBadge(
                                        drugCategory: cat,
                                        size: 18,
                                        showBorder: false,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(cat),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedDrugCategory = val;
                              _drugCategoryError = null;
                            });
                          },
                        ),
                        const SizedBox(height: 14),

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
                                    onChanged: (val) => setState(
                                      () => _selectedUsageRule = val,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        _fieldLabel(theme, 'Dosis per Konsumsi *'),
                        TextFormField(
                          controller: _doseController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(fontSize: 14),
                          decoration: _fieldDecoration(theme),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Dosis wajib diisi.';
                            }
                            final parsed = double.tryParse(
                              value.trim().replaceAll(',', '.'),
                            );
                            if (parsed == null) {
                              return 'Dosis harus berupa angka.';
                            }
                            if (parsed <= 0) {
                              return 'Dosis harus lebih dari 0.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel(theme, 'Jumlah Stok *'),
                                  TextFormField(
                                    controller: _stockController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    style: const TextStyle(fontSize: 14),
                                    decoration: _fieldDecoration(theme),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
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
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    style: const TextStyle(fontSize: 14),
                                    decoration: _fieldDecoration(theme),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Wajib diisi.';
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
                        const SizedBox(height: 14),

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
                                  ? 'Pilih tanggal kedaluwarsa'
                                  : DateFormat('dd MMM yyyy')
                                      .format(_selectedExpiryDate!),
                              style: TextStyle(
                                fontSize: 14,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Jadwal Jam Minum *',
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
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
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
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
                                        ? 'Pengingat aktif'
                                        : 'Pengingat nonaktif',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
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
                                  tooltip: 'Hapus jadwal ${item.time}',
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: theme.colorScheme.error,
                                  ),
                                  onPressed: () =>
                                      _confirmDeleteSchedule(index),
                                ),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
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
                            onPressed: _isSaving ? null : _saveChanges,
                            child: Text(
                              _isSaving ? 'Menyimpan...' : 'Simpan Perubahan',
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
                ],
              ),
      ),
    );
  }
}
