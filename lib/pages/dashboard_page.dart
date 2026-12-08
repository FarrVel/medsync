import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/medicine.dart';
import '../models/schedule.dart';
import '../providers/medicine_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/theme_provider.dart';
import '../repositories/log_repository.dart';
import '../widgets/alert_card.dart';
import '../widgets/schedule_tile.dart';

class AppRoutes {
  static const String dashboard = '/';
  static const String addMedicine = '/add-medicine';
  static const String inventory = '/inventory';
  static const String editMedicine = '/edit-medicine';
  static const String history = '/history';
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Future<void> _handleStatusChange(
    BuildContext context,
    DailyScheduleItem item,
    String newStatus,
  ) async {
    final scheduleProvider = context.read<ScheduleProvider>();
    final medicineProvider = context.read<MedicineProvider>();

    try {
      await scheduleProvider.updateConsumptionStatus(
        medicineId: item.medicine.id!,
        scheduleId: item.schedule.id!,
        newStatus: newStatus,
      );
      await medicineProvider.loadMedicines();

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status ${item.medicine.name} (${item.schedule.time}) diperbarui ke "$newStatus".',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } on InsufficientStockException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui status: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final todayFormatted = DateFormat('EEEE, dd MMM yyyy').format(
      DateTime.now(),
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.medication_liquid_rounded,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              'MedSync',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Inventaris Obat',
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.inventory);
            },
          ),
          IconButton(
            tooltip: 'Riwayat & Statistik',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.history);
            },
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              final isDark = themeProvider.isDarkActive(platformBrightness);
              return IconButton(
                tooltip: isDark ? 'Beralih ke Light Mode' : 'Beralih ke Dark Mode',
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
                onPressed: () =>
                    themeProvider.toggleTheme(platformBrightness),
              );
            },
          ),
        ],
      ),
      body: Consumer2<MedicineProvider, ScheduleProvider>(
        builder: (context, medicineProvider, scheduleProvider, _) {
          final totalToday = scheduleProvider.totalTodaySchedules;
          final takenToday = scheduleProvider.takenTodaySchedules;
          final compliancePct = scheduleProvider.todayCompliancePercentage;
          final pctFilled = compliancePct.round().clamp(0, 100);
          final pctEmpty = 100 - pctFilled;
          final alerts = medicineProvider.alertMedicines;
          final schedules = scheduleProvider.filteredDailySchedules;

          return RefreshIndicator(
            onRefresh: () async {
              await medicineProvider.loadMedicines();
              await scheduleProvider.refreshAll();
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
              children: [
                Text(
                  todayFormatted,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                // Compliance Progress Card (FR-01)
                Card(
                  elevation: 0,
                  color: theme.colorScheme.primaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Progres Kepatuhan Hari Ini',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            Text(
                              '${compliancePct.toStringAsFixed(0)}%',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          totalToday == 0
                              ? 'Belum ada jadwal minum obat hari ini.'
                              : '$takenToday dari $totalToday jadwal telah diminum',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer
                                .withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              if (pctFilled > 0)
                                Expanded(
                                  flex: pctFilled,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              if (pctEmpty > 0)
                                Expanded(
                                  flex: pctEmpty,
                                  child: const SizedBox.expand(),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.tonalIcon(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.inventory,
                                  );
                                },
                                icon: const Icon(Icons.medication_outlined),
                                label: Text(
                                  'Inventaris (${medicineProvider.medicines.length})',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.tonalIcon(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.history,
                                  );
                                },
                                icon: const Icon(Icons.insights_outlined),
                                label: const Text('Riwayat & Grafik'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (alerts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  AlertCard(
                    alertMedicines: alerts,
                    onTapMedicine: (Medicine medicine) {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.editMedicine,
                        arguments: medicine,
                      );
                    },
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  'Jadwal Minum Obat Hari Ini',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ConsumptionStatuses.filterValues.map((filter) {
                      final isSelected =
                          scheduleProvider.scheduleStatusFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (_) {
                            scheduleProvider.setScheduleStatusFilter(filter);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                if (totalToday == 0)
                  _EmptyDashboardState(
                    message:
                        'Belum ada obat dan jadwal minum yang tercatat.\nTekan tombol "+ Tambah Obat" untuk mulai mengatur jadwal.',
                  )
                else if (schedules.isEmpty)
                  _EmptyDashboardState(
                    message:
                        'Tidak ada jadwal dengan status "${scheduleProvider.scheduleStatusFilter}".',
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: schedules.length,
                    itemBuilder: (context, index) {
                      final item = schedules[index];
                      return ScheduleTile(
                        item: item,
                        onStatusChanged: (newStatus) =>
                            _handleStatusChange(context, item, newStatus),
                      );
                    },
                  ),
              ],
            ),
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

class _EmptyDashboardState extends StatelessWidget {
  final String message;

  const _EmptyDashboardState({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.35,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_note_outlined,
            size: 44,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
