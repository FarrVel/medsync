import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/medicine.dart';
import '../providers/medicine_provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/drug_category_badge.dart';
import '../widgets/medicine_card.dart';
import '../widgets/medsync_bottom_nav.dart';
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
              foregroundColor: Theme.of(ctx).colorScheme.onError,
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
    final linkColor = MedSyncColors.linkOf(context);

    final drugCategoryFilterOptions = [
      (label: 'Semua', value: 'Semua', color: null as Color?),
      (
        label: 'Bebas',
        value: DrugCategories.bebas,
        color: const Color(0xFF2E7D32),
      ),
      (
        label: 'Terbatas',
        value: DrugCategories.bebasTerbatas,
        color: const Color(0xFF1565C0),
      ),
      (
        label: 'Keras',
        value: DrugCategories.keras,
        color: const Color(0xFFC62828),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Consumer<MedicineProvider>(
          builder: (context, provider, _) {
            final filtered = provider.filteredMedicines;
            final totalAll = provider.medicines.length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Inventaris Obat',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          provider.resetFilters();
                        },
                        child: Text(
                          'Reset Filter',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: linkColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _searchController,
                    onChanged: provider.setSearchQuery,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Cari nama obat...',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: provider.searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Bersihkan pencarian',
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                provider.setSearchQuery('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: theme.colorScheme.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: MedSyncColors.tealPrimary,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Status Stok',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: StockStatuses.filterValues.map((status) {
                      final selected = provider.stockFilter == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => provider.setStockFilter(status),
                          child: Container(
                            height: 44,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? MedSyncColors.tealPrimary
                                  : theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: selected
                                    ? MedSyncColors.tealPrimary
                                    : theme.colorScheme.outlineVariant,
                              ),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? MedSyncColors.onTealPrimary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Golongan Obat',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: drugCategoryFilterOptions.map((opt) {
                      final selected =
                          provider.drugCategoryFilter == opt.value;
                      final unselectedFg = opt.color ??
                          theme.colorScheme.onSurfaceVariant;

                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () =>
                              provider.setDrugCategoryFilter(opt.value),
                          child: Container(
                            height: 44,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? MedSyncColors.tealPrimary
                                  : theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: selected
                                    ? MedSyncColors.tealPrimary
                                    : theme.colorScheme.outlineVariant,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (opt.value != 'Semua') ...[
                                  DrugCategoryBadge(
                                    drugCategory: opt.value,
                                    size: 14,
                                    showBorder: false,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  opt.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? MedSyncColors.onTealPrimary
                                        : (theme.brightness == Brightness.dark &&
                                                opt.color != null
                                            ? theme.colorScheme.onSurface
                                            : unselectedFg),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: totalAll == 0
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 48,
                                  color: MedSyncColors.tealPrimary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Inventaris obat masih kosong.\nTambahkan obat pertama Anda untuk mulai memantau stok.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color:
                                        theme.colorScheme.onSurfaceVariant,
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
                                      size: 48,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Tidak ada obat yang cocok dengan pencarian atau filter yang dipilih.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 0, 20, 88),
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
                                  onDelete: () => _confirmDeleteMedicine(
                                    context,
                                    medicine,
                                  ),
                                );
                              },
                            ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: SizedBox(
        height: 52,
        child: FloatingActionButton.extended(
          backgroundColor: MedSyncColors.limeAccent,
          foregroundColor: MedSyncColors.onLimeAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          onPressed: () {
            Navigator.pushNamed(context, AppRoutes.addMedicine);
          },
          label: const Text(
            '+ Tambah Obat',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      bottomNavigationBar: const MedSyncBottomNav(
        currentRoute: AppRoutes.inventory,
      ),
    );
  }
}
