import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/consumption_log.dart';
import '../models/medicine.dart';
import '../models/schedule.dart';
import '../providers/medicine_provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/bar_chart.dart';
import '../widgets/medsync_bottom_nav.dart';
import 'dashboard_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  String _unitForCategory(String? category) {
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

  String _formatShortDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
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
    final dd = parsed.day.toString().padLeft(2, '0');
    return '$dd ${months[parsed.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Consumer2<MedicineProvider, ScheduleProvider>(
          builder: (context, medicineProvider, scheduleProvider, _) {
            final isWeekly = scheduleProvider.isWeeklyPeriod;
            final logs = scheduleProvider.historyLogs;
            final compliancePct = scheduleProvider.periodCompliancePercentage;

            final tabs = [
              (label: 'Hari Ini', weekly: false),
              (label: '7 Hari Terakhir', weekly: true),
            ];

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                Text(
                  'Riwayat & Statistik',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 14),

                // Segmented 2-Tab Switcher
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: tabs.map((tab) {
                      final selected = isWeekly == tab.weekly;
                      return Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            scheduleProvider.setHistoryPeriod(
                              weekly: tab.weekly,
                            );
                          },
                          child: Container(
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? MedSyncColors.tealPrimary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              tab.label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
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
                const SizedBox(height: 14),

                // Compliance Chart Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Grafik Kepatuhan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD7DF23),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Rata-rata: ${compliancePct.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF262B00),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ComplianceBarChart(
                        points: scheduleProvider.weeklyCompliance,
                        showTodayOnly: !isWeekly,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Stock Distribution Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Distribusi Status Stok Obat',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10),
                      StockDistributionBarChart(
                        distribution: medicineProvider.stockDistribution,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  'Riwayat Konsumsi & Restock',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 10),

                if (logs.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.history_toggle_off_rounded,
                          size: 40,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Belum ada riwayat konsumsi atau restock pada periode ini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      final isRestock = log.logType == LogTypes.restock;
                      final isTaken =
                          log.status == ConsumptionStatuses.sudahDiminum;
                      final unit = _unitForCategory(log.medicineCategory);

                      final Color badgeBg;
                      final Color badgeFg;
                      final String symbol;
                      final String subtitleText;

                      if (isRestock) {
                        badgeBg = const Color(0xFFD7DF23);
                        badgeFg = const Color(0xFF262B00);
                        symbol = '+';
                        subtitleText =
                            'Restock +${Medicine.formatQuantity(log.amount)} $unit';
                      } else if (isTaken) {
                        badgeBg = isDark
                            ? const Color(0xFF0D3B36)
                            : const Color(0xFFD5F3EF);
                        badgeFg = isDark
                            ? const Color(0xFF8FF3E8)
                            : const Color(0xFF00594F);
                        symbol = '✓';
                        subtitleText =
                            'Sudah Diminum (-${Medicine.formatQuantity(log.amount)} $unit)';
                      } else {
                        badgeBg = isDark
                            ? const Color(0xFF3A3A38)
                            : const Color(0xFFE8E7E6);
                        badgeFg = isDark
                            ? const Color(0xFFD0CFCD)
                            : const Color(0xFF4A4947);
                        symbol = '✕';
                        subtitleText = 'Terlewat (stok tidak berkurang)';
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                symbol,
                                style: TextStyle(
                                  color: badgeFg,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.medicineName ??
                                        'Obat #${log.medicineId}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    subtitleText,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  log.logTime,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  _formatShortDate(log.logDate),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const MedSyncBottomNav(
        currentRoute: AppRoutes.history,
      ),
    );
  }
}
