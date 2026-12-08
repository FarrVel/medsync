import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Obat & Jadwal'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Obat *',
                hintText: 'Contoh: Paracetamol 500mg',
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
            const SizedBox(height: 18),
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
                final isSelected = _selectedDrugCategory == cat;
                return ChoiceChip(
                  avatar: DrugCategoryBadge(drugCategory: cat, size: 18),
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedDrugCategory = selected ? cat : null;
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
            const SizedBox(height: 18),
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
                    onChanged: (val) => setState(() => _selectedCategory = val),
                    validator: (val) =>
                        val == null ? 'Pilih kategori sediaan.' : null,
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
                    validator: (val) =>
                        val == null ? 'Pilih aturan pakai.' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _doseController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Dosis per Konsumsi *',
                hintText: 'Contoh: 1 atau 5 (harus > 0)',
                prefixIcon: Icon(Icons.vaccines_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Dosis per konsumsi wajib diisi.';
                }
                final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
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
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stockController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Stok Saat Ini *',
                      hintText: 'Contoh: 10',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Stok wajib diisi.';
                      }
                      final parsed =
                          double.tryParse(value.trim().replaceAll(',', '.'));
                      if (parsed == null) {
                        return 'Stok harus berupa angka.';
                      }
                      if (parsed < 0) {
                        return 'Stok tidak boleh negatif.';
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
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Batas Minimum *',
                      hintText: 'Contoh: 3',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Batas minimum wajib diisi.';
                      }
                      final parsed =
                          double.tryParse(value.trim().replaceAll(',', '.'));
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
                      ? 'Ketuk untuk memilih tanggal kedaluwarsa'
                      : DateFormat('dd MMMM yyyy').format(_selectedExpiryDate!),
                  style: TextStyle(
                    color: _selectedExpiryDate == null
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jadwal Jam Minum Harian *',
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
            if (_schedules.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.4,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Belum ada jam minum obat. Tambahkan minimal satu jadwal harian.',
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...List.generate(_schedules.length, (index) {
                final item = _schedules[index];
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: ListTile(
                    leading: IconButton(
                      tooltip: 'Ubah Jam',
                      icon: const Icon(Icons.access_time_filled),
                      onPressed: () => _editScheduleTime(index),
                    ),
                    title: Text(
                      'Pukul ${item.time}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      item.reminderEnabled
                          ? 'Pengingat notifikasi aktif'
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
                          tooltip: 'Hapus Jam',
                          icon: Icon(
                            Icons.remove_circle_outline,
                            color: theme.colorScheme.error,
                          ),
                          onPressed: () {
                            setState(() => _schedules.removeAt(index));
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
                onPressed: _isSaving ? null : _submit,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Obat & Jadwal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
