import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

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
          stock: widget.medicine.stock + amount,
        ),
      );

      if (!mounted) return;
      setState(() {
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
      appBar: AppBar(
        title: const Text('Edit Obat & Restock'),
        actions: [
          IconButton(
            tooltip: 'Hapus Obat',
            icon: Icon(
              Icons.delete_outline,
              color: theme.colorScheme.error,
            ),
            onPressed: _confirmDeleteMedicine,
          ),
        ],
      ),
      body: _isLoadingSchedules
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Quick Restock Section (FR-07 & PRD 5.4)
                Card(
                  elevation: 0,
                  color: theme.colorScheme.secondaryContainer.withValues(
                    alpha: 0.65,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Restock Cepat',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            StockStatusChip(status: _currentStockStatus),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tambahkan stok pembelian ulang dan catat otomatis ke riwayat Restock.',
                          style: theme.textTheme.bodySmall,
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
                                decoration: InputDecoration(
                                  labelText: 'Jumlah Tambahan Stok',
                                  hintText: 'Contoh: 10',
                                  isDense: true,
                                  filled: true,
                                  fillColor: theme.colorScheme.surface,
                                  border: const OutlineInputBorder(),
                                  errorText: _restockError,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed:
                                    _isRestocking ? null : _handleQuickRestock,
                                icon: const Icon(Icons.add_shopping_cart),
                                label: const Text('Restock'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama Obat *',
                          prefixIcon: Icon(Icons.medication_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama obat wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Golongan Obat *',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: DrugCategories.values.map((cat) {
                          final selected = _selectedDrugCategory == cat;
                          return ChoiceChip(
                            avatar:
                                DrugCategoryBadge(drugCategory: cat, size: 18),
                            label: Text(cat),
                            selected: selected,
                            onSelected: (val) {
                              setState(() {
                                _selectedDrugCategory = val ? cat : null;
                                if (_selectedDrugCategory != null) {
                                  _drugCategoryError = null;
                                }
                              });
                            },
                          );
                        }).toList(),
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
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedCategory,
                              decoration: const InputDecoration(
                                labelText: 'Kategori Sediaan *',
                                border: OutlineInputBorder(),
                              ),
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
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedUsageRule,
                              decoration: const InputDecoration(
                                labelText: 'Aturan Pakai *',
                                border: OutlineInputBorder(),
                              ),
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
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _doseController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Dosis per Konsumsi *',
                          border: OutlineInputBorder(),
                        ),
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
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _stockController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Jumlah Stok *',
                                border: OutlineInputBorder(),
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
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _minStockController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Batas Minimum *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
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
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _pickExpiryDate,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Tanggal Kedaluwarsa *',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.event_outlined),
                            errorText: _expiryDateError,
                          ),
                          child: Text(
                            _selectedExpiryDate == null
                                ? 'Pilih tanggal kedaluwarsa'
                                : DateFormat('dd MMMM yyyy')
                                    .format(_selectedExpiryDate!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Jadwal Jam Minum *',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: _addScheduleTime,
                            icon: const Icon(Icons.add_alarm),
                            label: const Text('Tambah Jam'),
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
                      const SizedBox(height: 8),
                      ...List.generate(_schedules.length, (index) {
                        final item = _schedules[index];
                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: ListTile(
                            leading: IconButton(
                              tooltip: 'Ubah Jam',
                              icon: const Icon(Icons.access_time_filled),
                              onPressed: () => _editScheduleTime(index),
                            ),
                            title: Text(
                              'Pukul ${item.time}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              item.reminderEnabled
                                  ? 'Pengingat aktif'
                                  : 'Pengingat nonaktif',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Switch(
                                  value: item.reminderEnabled,
                                  onChanged: (val) {
                                    setState(() => item.reminderEnabled = val);
                                  },
                                ),
                                IconButton(
                                  tooltip: 'Hapus Jadwal Ini',
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: theme.colorScheme.error,
                                  ),
                                  onPressed: () =>
                                      _confirmDeleteSchedule(index),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                          ),
                          onPressed: _isSaving ? null : _saveChanges,
                          icon: const Icon(Icons.save_outlined),
                          label: Text(
                            _isSaving ? 'Menyimpan...' : 'Simpan Perubahan',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
