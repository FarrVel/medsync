import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/medicine.dart';
import 'drug_category_badge.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onEditOrRestock;
  final VoidCallback onDelete;

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.onEditOrRestock,
    required this.onDelete,
  });

  String _formattedExpiry(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat('dd MMM yyyy').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daysLeft = medicine.daysUntilExpiry();
    final expiryWarning = daysLeft <= 30;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DrugCategoryBadge(
                  drugCategory: medicine.drugCategory,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medicine.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${medicine.drugCategory} • ${medicine.category} • ${medicine.usageRule}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StockStatusChip(status: medicine.stockStatus),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.55,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _InfoColumn(
                      label: 'Sisa Stok',
                      value:
                          '${Medicine.formatQuantity(medicine.stock)} ${medicine.unitLabel}',
                      subValue:
                          'Min. ${Medicine.formatQuantity(medicine.minStock)}',
                    ),
                  ),
                  Expanded(
                    child: _InfoColumn(
                      label: 'Dosis Minum',
                      value:
                          '${Medicine.formatQuantity(medicine.dose)} ${medicine.unitLabel}',
                      subValue: medicine.usageRule,
                    ),
                  ),
                  Expanded(
                    child: _InfoColumn(
                      label: 'Kedaluwarsa',
                      value: _formattedExpiry(medicine.expiryDate),
                      subValue: daysLeft < 0
                          ? 'Sudah lewat!'
                          : (expiryWarning ? '$daysLeft hari lagi' : 'Aman'),
                      highlightError: expiryWarning,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEditOrRestock,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit & Restock'),
                ),
                const SizedBox(width: 6),
                TextButton.icon(
                  onPressed: onDelete,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Hapus'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final String label;
  final String value;
  final String subValue;
  final bool highlightError;

  const _InfoColumn({
    required this.label,
    required this.value,
    required this.subValue,
    this.highlightError = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: highlightError ? theme.colorScheme.error : null,
          ),
        ),
        Text(
          subValue,
          style: theme.textTheme.labelSmall?.copyWith(
            color: highlightError
                ? theme.colorScheme.error
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
