import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/medicine.dart';
import '../providers/medicine_provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/drug_category_badge.dart';
import '../widgets/medicine_card.dart';
import 'dashboard_page.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<MedicineProvider>().searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteMedicine(
    BuildContext context,
    Medicine medicine,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus Obat'),
        content: Text(
          'Hapus "${medicine.name}" dari inventaris?\n\n'
          'Seluruh jadwal minum, pengingat notifikasi, dan riwayat konsumsi yang terkait dengan obat ini juga akan ikut dihapus secara permanen.',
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
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final medicineProvider = context.read<MedicineProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();

    await medicineProvider.deleteMedicine(medicine.id!);
    await scheduleProvider.refreshAll();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Obat "${medicine.name}" telah dihapus.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final drugCategoryFilterOptions = [
      (label: 'Semua', value: 'Semua'),
      (label: 'Bebas', value: DrugCategories.bebas),
      (label: 'Bebas Terbatas', value: DrugCategories.bebasTerbatas),
      (label: 'Keras', value: DrugCategories.keras),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventaris & Cari Obat'),
        actions: [
          IconButton(
            tooltip: 'Reset Filter',
            icon: const Icon(Icons.filter_alt_off_outlined),
            onPressed: () {
              _searchController.clear();
              context.read<MedicineProvider>().resetFilters();
            },
          ),
        ],
      ),
      body: Consumer<MedicineProvider>(
        builder: (context, provider, _) {
          final filtered = provider.filteredMedicines;
          final totalAll = provider.medicines.length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: provider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari nama obat secara real-time...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: provider.searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Bersihkan pencarian',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    isDense: true,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Filter Status Stok',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: StockStatuses.filterValues.map((status) {
                    final selected = provider.stockFilter == status;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(status),
                        selected: selected,
                        onSelected: (_) => provider.setStockFilter(status),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Filter Golongan Obat',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: drugCategoryFilterOptions.map((opt) {
                    final selected = provider.drugCategoryFilter == opt.value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: opt.value == 'Semua'
                            ? null
                            : DrugCategoryBadge(
                                drugCategory: opt.value,
                                size: 16,
                              ),
                        label: Text(opt.label),
                        selected: selected,
                        onSelected: (_) =>
                            provider.setDrugCategoryFilter(opt.value),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const Divider(height: 12),
              Expanded(
                child: totalAll == 0
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 52,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Inventaris obat masih kosong.\nTambahkan obat pertama Anda untuk mulai memantau stok.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : filtered.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search_off_rounded,
                                    size: 52,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Tidak ada obat yang cocok dengan pencarian atau filter yang dipilih.',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 84),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final medicine = filtered[index];
                              return MedicineCard(
                                medicine: medicine,
                                onEditOrRestock: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.editMedicine,
                                    arguments: medicine,
                                  );
                                },
                                onDelete: () =>
                                    _confirmDeleteMedicine(context, medicine),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.addMedicine);
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Obat'),
      ),
    );
  }
}
