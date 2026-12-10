import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/medicine.dart';
import '../models/schedule.dart';
import '../providers/medicine_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/theme_provider.dart';
import '../repositories/log_repository.dart';
import '../widgets/alert_card.dart';
import '../widgets/medsync_bottom_nav.dart';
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

  static String formatIndonesianToday(DateTime date) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final dayName = days[date.weekday - 1];
    final dd = date.day.toString().padLeft(2, '0');
    final monthName = months[date.month - 1];
    return '$dayName, $dd $monthName ${date.year}';
  }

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
    final todayFormatted = formatIndonesianToday(DateTime.now());

    final filterItems = [
      (label: 'Semua', value: 'Semua'),
      (label: 'Belum', value: ConsumptionStatuses.belumDiminum),
      (label: 'Diminum', value: ConsumptionStatuses.sudahDiminum),
      (label: 'Terlewat', value: ConsumptionStatuses.terlewat),
    ];

    return Scaffold(
      body: SafeArea(
        child: Consumer2<MedicineProvider, ScheduleProvider>(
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
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 92),
                children: [
                  // Header (Date + MedSync + Dark Mode Button)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            todayFormatted,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'MedSync',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      Consumer<ThemeProvider>(
                        builder: (context, themeProvider, _) {
                          final isDark =
                              themeProvider.isDarkActive(platformBrightness);
                          return Semantics(
                            button: true,
                            label: 'Ganti mode terang atau gelap',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => themeProvider
                                  .toggleTheme(platformBrightness),
                              child: Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: theme.colorScheme.outlineVariant,
                                  ),
                                ),
                                child: Icon(
                                  isDark
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                  size: 20,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Hero Compliance Card (#00B8A7 + #D7DF23 bar)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: MedSyncColors.tealPrimary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Progres Kepatuhan Hari Ini',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: MedSyncColors.onTealPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${compliancePct.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                                color: MedSyncColors.onTealPrimary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                totalToday == 0
                                    ? 'Belum ada jadwal\nminum obat hari ini'
                                    : '$takenToday dari $totalToday jadwal\ntelah diminum',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: MedSyncColors.onTealPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              if (pctFilled > 0)
                                Expanded(
                                  flex: pctFilled,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: MedSyncColors.limeAccent,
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
                      ],
                    ),
                  ),

                  if (alerts.isNotEmpty) ...[
                    const SizedBox(height: 16),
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
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: filterItems.map((item) {
                        final isSelected =
                            scheduleProvider.scheduleStatusFilter == item.value;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () {
                              scheduleProvider
                                  .setScheduleStatusFilter(item.value);
                            },
                            child: Container(
                              height: 44,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? MedSyncColors.tealPrimary
                                    : theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: isSelected
                                      ? MedSyncColors.tealPrimary
                                      : theme.colorScheme.outlineVariant,
                                ),
                              ),
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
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
                  const SizedBox(height: 12),

                  if (totalToday == 0)
                    _EmptyDashboardState(
                      message:
                          'Belum ada obat dan jadwal minum yang tercatat.\nTekan tombol "+ Tambah Obat" untuk mulai mengatur jadwal.',
                    )
                  else if (schedules.isEmpty)
                    _EmptyDashboardState(
                      message:
                          'Tidak ada jadwal dengan filter "${scheduleProvider.scheduleStatusFilter}".',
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
        currentRoute: AppRoutes.dashboard,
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
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_note_outlined,
            size: 40,
            color: MedSyncColors.tealPrimary,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
