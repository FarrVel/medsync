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

  ({Color bg, Color fg}) _statusAppearance(
    String status,
    ThemeData theme,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    switch (status) {
      case ConsumptionStatuses.sudahDiminum:
        return (
          bg: isDark ? const Color(0xFF0D3B36) : const Color(0xFFD5F3EF),
          fg: isDark ? const Color(0xFF8FF3E8) : const Color(0xFF00594F),
        );
      case ConsumptionStatuses.terlewat:
        return (
          bg: isDark ? const Color(0xFF5C1B1B) : const Color(0xFFFFEBEE),
          fg: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFB3261E),
        );
      case ConsumptionStatuses.belumDiminum:
      default:
        return (
          bg: theme.colorScheme.surfaceContainerHighest,
          fg: theme.colorScheme.onSurfaceVariant,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final med = item.medicine;
    final sched = item.schedule;
    final statusStyle = _statusAppearance(item.status, theme);

    final options = [
      (label: 'Belum', value: ConsumptionStatuses.belumDiminum),
      (label: 'Diminum', value: ConsumptionStatuses.sudahDiminum),
      (label: 'Terlewat', value: ConsumptionStatuses.terlewat),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0EBBCB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  sched.time,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF062B28),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              DrugCategoryBadge(
                drugCategory: med.drugCategory,
                size: 18,
                showBorder: false,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      med.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${Medicine.formatQuantity(med.dose)} ${med.unitLabel} • ${med.usageRule}',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusStyle.bg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.status == ConsumptionStatuses.sudahDiminum
                      ? 'Sudah Diminum'
                      : (item.status == ConsumptionStatuses.terlewat
                          ? 'Terlewat'
                          : 'Belum'),
                  style: TextStyle(
                    color: statusStyle.fg,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(options.length, (idx) {
              final opt = options[idx];
              final selected = item.status == opt.value;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: idx == 0 ? 0 : 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      if (!selected) {
                        onStatusChanged(opt.value);
                      }
                    },
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF00B8A7)
                            : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF00B8A7)
                              : theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Text(
                        opt.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? const Color(0xFF062B28)
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
