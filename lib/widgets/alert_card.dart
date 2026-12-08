import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/medicine.dart';
import 'drug_category_badge.dart';

class AlertCard extends StatelessWidget {
  final List<Medicine> alertMedicines;
  final void Function(Medicine medicine) onTapMedicine;

  const AlertCard({
    super.key,
    required this.alertMedicines,
    required this.onTapMedicine,
  });

  String _formatDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat('dd MMM yyyy').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    if (alertMedicines.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg =
        isDark ? const Color(0xFF3A2412) : const Color(0xFFFFF8E1);
    final borderColor =
        isDark ? const Color(0xFFFFB74D) : const Color(0xFFFFA000);

    return Card(
      elevation: 0,
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor.withValues(alpha: 0.65)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.notifications_active_outlined,
                  color: isDark ? const Color(0xFFFFCC80) : Colors.orange[900],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Peringatan Dini Stok & Kedaluwarsa (${alertMedicines.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color:
                          isDark ? const Color(0xFFFFE0B2) : Colors.orange[900],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...alertMedicines.map((med) {
              final daysLeft = med.daysUntilExpiry();
              final reasons = <String>[];
              if (med.stock <= 0) {
                reasons.add('Stok Habis (0 ${med.unitLabel})');
              } else if (med.needsStockAlert) {
                reasons.add(
                  'Stok Menipis (${Medicine.formatQuantity(med.stock)} ${med.unitLabel})',
                );
              }
              if (daysLeft < 0) {
                reasons.add('Sudah Kedaluwarsa (${_formatDate(med.expiryDate)})');
              } else if (daysLeft <= 30) {
                reasons.add(
                  'Kedaluwarsa $daysLeft hari lagi (${_formatDate(med.expiryDate)})',
                );
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onTapMedicine(med),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        DrugCategoryBadge(
                          drugCategory: med.drugCategory,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                med.name,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                reasons.join(' • '),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: med.stock <= 0 || daysLeft < 0
                                      ? theme.colorScheme.error
                                      : (isDark
                                          ? const Color(0xFFFFCC80)
                                          : Colors.orange[900]),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => onTapMedicine(med),
                          icon: const Icon(Icons.add_box_outlined, size: 16),
                          label: const Text('Kelola'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
