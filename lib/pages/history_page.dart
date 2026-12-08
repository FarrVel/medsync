import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/consumption_log.dart';
import '../models/medicine.dart';
import '../models/schedule.dart';
import '../providers/medicine_provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/bar_chart.dart';
import '../widgets/drug_category_badge.dart';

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

  String _formatLogDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    return DateFormat('dd MMM yyyy').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat & Statistik'),
      ),
      body: Consumer2<MedicineProvider, ScheduleProvider>(
        builder: (context, medicineProvider, scheduleProvider, _) {
          final isWeekly = scheduleProvider.isWeeklyPeriod;
          final logs = scheduleProvider.historyLogs;
          final compliancePct = scheduleProvider.periodCompliancePercentage;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Periode Tampilan',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Hari Ini'),
                        selected: !isWeekly,
                        onSelected: (selected) {
                          if (selected) {
                            scheduleProvider.setHistoryPeriod(weekly: false);
                          }
                        },
                      ),
                      ChoiceChip(
                        label: const Text('7 Hari Terakhir'),
                        selected: isWeekly,
                        onSelected: (selected) {
                          if (selected) {
                            scheduleProvider.setHistoryPeriod(weekly: true);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isWeekly
                        ? 'Grafik Kepatuhan 7 Hari Terakhir'
                        : 'Grafik Kepatuhan Hari Ini',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Rata-rata: ${compliancePct.toStringAsFixed(0)}%',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ComplianceBarChart(
                points: scheduleProvider.weeklyCompliance,
                showTodayOnly: !isWeekly,
              ),
              const SizedBox(height: 20),
              Text(
                'Distribusi Status Stok Obat',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              StockDistributionBarChart(
                distribution: medicineProvider.stockDistribution,
              ),
              const SizedBox(height: 22),
              Text(
                isWeekly
                    ? 'Riwayat Konsumsi & Restock (7 Hari Terakhir)'
                    : 'Riwayat Konsumsi & Restock (Hari Ini)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              if (logs.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.35,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.history_toggle_off_rounded,
                        size: 44,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Belum ada riwayat konsumsi atau restock pada periode ini.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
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

                    final Color accentColor;
                    final IconData iconData;
                    final String subtitleText;

                    if (isRestock) {
                      accentColor = const Color(0xFF1565C0);
                      iconData = Icons.add_box_rounded;
                      subtitleText =
                          'Restock +${Medicine.formatQuantity(log.amount)} $unit';
                    } else if (isTaken) {
                      accentColor = const Color(0xFF2E7D32);
                      iconData = Icons.check_circle_rounded;
                      subtitleText =
                          'Sudah Diminum (-${Medicine.formatQuantity(log.amount)} $unit)';
                    } else {
                      accentColor = const Color(0xFFC62828);
                      iconData = Icons.cancel_rounded;
                      subtitleText = 'Terlewat (stok tidak berkurang)';
                    }

                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.65,
                          ),
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: accentColor.withValues(alpha: 0.14),
                          child: Icon(iconData, color: accentColor, size: 20),
                        ),
                        title: Row(
                          children: [
                            if (log.drugCategory != null) ...[
                              DrugCategoryBadge(
                                drugCategory: log.drugCategory!,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: Text(
                                log.medicineName ?? 'Obat #${log.medicineId}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(subtitleText),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              log.logTime,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _formatLogDate(log.logDate),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
