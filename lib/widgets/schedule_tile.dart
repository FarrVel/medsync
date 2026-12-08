import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../models/schedule.dart';
import 'drug_category_badge.dart';

class ScheduleTile extends StatelessWidget {
  final DailyScheduleItem item;
  final ValueChanged<String> onStatusChanged;

  const ScheduleTile({
    super.key,
    required this.item,
    required this.onStatusChanged,
  });

  ({Color bg, Color fg, IconData icon}) _statusAppearance(
    String status,
    ThemeData theme,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    switch (status) {
      case ConsumptionStatuses.sudahDiminum:
        return (
          bg: isDark ? const Color(0xFF1B5E20) : const Color(0xFFE8F5E9),
          fg: isDark ? const Color(0xFFA5D6A7) : const Color(0xFF1B5E20),
          icon: Icons.check_circle,
        );
      case ConsumptionStatuses.terlewat:
        return (
          bg: isDark ? const Color(0xFFB71C1C) : const Color(0xFFFFEBEE),
          fg: isDark ? const Color(0xFFEF9A9A) : const Color(0xFFB71C1C),
          icon: Icons.cancel_outlined,
        );
      case ConsumptionStatuses.belumDiminum:
      default:
        return (
          bg: theme.colorScheme.surfaceContainerHighest,
          fg: theme.colorScheme.onSurfaceVariant,
          icon: Icons.schedule,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final med = item.medicine;
    final sched = item.schedule;
    final statusStyle = _statusAppearance(item.status, theme);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        sched.reminderEnabled
                            ? Icons.alarm_on
                            : Icons.alarm_off,
                        size: 16,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        sched.time,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                DrugCategoryBadge(drugCategory: med.drugCategory, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Dosis: ${Medicine.formatQuantity(med.dose)} ${med.unitLabel} • ${med.usageRule}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusStyle.bg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusStyle.icon, size: 14, color: statusStyle.fg),
                      const SizedBox(width: 4),
                      Text(
                        item.status,
                        style: TextStyle(
                          color: statusStyle.fg,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Sisa stok: ${Medicine.formatQuantity(med.stock)} ${med.unitLabel}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: med.needsStockAlert
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Wrap(
                  spacing: 6,
                  children: ConsumptionStatuses.values.map((statusOption) {
                    final selected = item.status == statusOption;
                    return ChoiceChip(
                      label: Text(
                        statusOption == ConsumptionStatuses.sudahDiminum
                            ? 'Diminum'
                            : (statusOption ==
                                    ConsumptionStatuses.belumDiminum
                                ? 'Belum'
                                : 'Terlewat'),
                        style: const TextStyle(fontSize: 12),
                      ),
                      selected: selected,
                      visualDensity: VisualDensity.compact,
                      onSelected: (isSelected) {
                        if (isSelected && !selected) {
                          onStatusChanged(statusOption);
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
