import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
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
    final cardBg = theme.colorScheme.surface;
    const borderColor = Color(0xFFD7DF23);
    final linkColor = MedSyncColors.linkOf(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Peringatan Stok & Kedaluwarsa (${alertMedicines.length})',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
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
              reasons.add('Kedaluwarsa $daysLeft hari lagi');
            }

            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onTapMedicine(med),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      DrugCategoryBadge(
                        drugCategory: med.drugCategory,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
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
                            Text(
                              reasons.join(' • '),
                              style: TextStyle(
                                fontSize: 12,
                                color: med.stock <= 0 || daysLeft < 0
                                    ? theme.colorScheme.error
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Kelola',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: linkColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
