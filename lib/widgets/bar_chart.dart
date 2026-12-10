import 'package:material_ui/material_ui.dart';

import '../main.dart';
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
    final trackColor = MedSyncColors.trackOf(context);
    final visiblePoints =
        showTodayOnly && points.isNotEmpty ? [points.last] : points;

    final hasSchedules =
        visiblePoints.any((point) => point.totalSchedules > 0);

    if (visiblePoints.isEmpty || !hasSchedules) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'Belum ada jadwal aktif untuk menampilkan grafik kepatuhan.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(visiblePoints.length, (index) {
          final point = visiblePoints[index];
          final isLatest = index == visiblePoints.length - 1;
          final ratio = (point.percentage / 100.0).clamp(0.0, 1.0);
          final flexFilled = (ratio * 100).round();
          final flexEmpty = 100 - flexFilled;
          final barColor = isLatest
              ? const Color(0xFF0EBBCB)
              : const Color(0xFF00B8A7);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${point.percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Container(
                      width: showTodayOnly ? 56 : 22,
                      decoration: BoxDecoration(
                        color: trackColor,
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
                                  color: barColor,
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
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }),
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
    final trackColor = MedSyncColors.trackOf(context);
    final aman = distribution[StockStatuses.aman] ?? 0;
    final menipis = distribution[StockStatuses.menipis] ?? 0;
    final habis = distribution[StockStatuses.habis] ?? 0;
    final total = aman + menipis + habis;

    if (total == 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'Belum ada data obat untuk grafik distribusi stok.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final rows = [
      (
        label: 'Aman',
        count: aman,
        color: const Color(0xFF00B8A7),
      ),
      (
        label: 'Menipis',
        count: menipis,
        color: const Color(0xFFD7DF23),
      ),
      (
        label: 'Habis',
        count: habis,
        color: const Color(0xFFC62828),
      ),
    ];

    return Column(
      children: rows.map((entry) {
        final filled = ((entry.count / total) * 100).round();
        final empty = 100 - filled;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                child: Text(
                  entry.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: trackColor,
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
                width: 48,
                child: Text(
                  '${entry.count} obat',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
