import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../providers/schedule_provider.dart';

/// Native Flutter bar charts built strictly with [Container], [Row], [Column],
/// and [Expanded] without any external chart library (PRD FR-10).
class ComplianceBarChart extends StatelessWidget {
  final List<DailyCompliancePoint> points;
  final bool showTodayOnly;

  const ComplianceBarChart({
    super.key,
    required this.points,
    this.showTodayOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visiblePoints = showTodayOnly && points.isNotEmpty
        ? [points.last]
        : points;

    final hasSchedules =
        visiblePoints.any((point) => point.totalSchedules > 0);

    if (visiblePoints.isEmpty || !hasSchedules) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.4,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'Belum ada jadwal aktif untuk menampilkan grafik kepatuhan.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.35,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: visiblePoints.map((point) {
                final ratio = (point.percentage / 100.0).clamp(0.0, 1.0);
                final flexFilled = (ratio * 100).round();
                final flexEmpty = 100 - flexFilled;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        Text(
                          '${point.percentage.toStringAsFixed(0)}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Container(
                            width: showTodayOnly ? 48 : 22,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                if (flexEmpty > 0)
                                  Expanded(
                                    flex: flexEmpty,
                                    child: const SizedBox.expand(),
                                  ),
                                if (flexFilled > 0)
                                  Expanded(
                                    flex: flexFilled,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          point.shortLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class StockDistributionBarChart extends StatelessWidget {
  final Map<String, int> distribution;

  const StockDistributionBarChart({
    super.key,
    required this.distribution,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final aman = distribution[StockStatuses.aman] ?? 0;
    final menipis = distribution[StockStatuses.menipis] ?? 0;
    final habis = distribution[StockStatuses.habis] ?? 0;
    final total = aman + menipis + habis;

    if (total == 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.4,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'Belum ada data obat untuk grafik distribusi stok.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final rows = [
      (
        label: 'Aman',
        count: aman,
        color: const Color(0xFF2E7D32),
      ),
      (
        label: 'Menipis',
        count: menipis,
        color: const Color(0xFFEF6C00),
      ),
      (
        label: 'Habis',
        count: habis,
        color: const Color(0xFFC62828),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.35,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: rows.map((entry) {
          final filled = ((entry.count / total) * 100).round();
          final empty = 100 - filled;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 68,
                  child: Text(
                    entry.label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        if (filled > 0)
                          Expanded(
                            flex: filled,
                            child: Container(
                              decoration: BoxDecoration(
                                color: entry.color,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        if (empty > 0)
                          Expanded(
                            flex: empty,
                            child: const SizedBox.expand(),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 54,
                  child: Text(
                    '${entry.count} obat',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
