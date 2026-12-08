import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';

/// Circular badge representing Indonesian drug classification:
/// - Obat Bebas: Green circle
/// - Obat Bebas Terbatas: Blue circle
/// - Obat Keras: Red circle with letter 'K'
class DrugCategoryBadge extends StatelessWidget {
  final String drugCategory;
  final bool showLabel;
  final double size;

  const DrugCategoryBadge({
    super.key,
    required this.drugCategory,
    this.showLabel = false,
    this.size = 24,
  });

  static Color badgeColor(String drugCategory) {
    switch (drugCategory) {
      case DrugCategories.bebas:
        return const Color(0xFF2E7D32); // Green
      case DrugCategories.bebasTerbatas:
        return const Color(0xFF1565C0); // Blue
      case DrugCategories.keras:
        return const Color(0xFFC62828); // Red
      default:
        return Colors.teal;
    }
  }

  static String shortLabel(String drugCategory) {
    switch (drugCategory) {
      case DrugCategories.bebas:
        return 'Bebas';
      case DrugCategories.bebasTerbatas:
        return 'Bebas Terbatas';
      case DrugCategories.keras:
        return 'Keras';
      default:
        return drugCategory;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = badgeColor(drugCategory);
    final isKeras = drugCategory == DrugCategories.keras;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final circle = Semantics(
      label: 'Golongan $drugCategory',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? Colors.white70 : Colors.black87,
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.25),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: isKeras
            ? Text(
                'K',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: size * 0.54,
                  height: 1.0,
                ),
              )
            : null,
      ),
    );

    if (!showLabel) return circle;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        circle,
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            drugCategory,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Rectangular/stadium chip with text label for stock status, visually
/// distinct in shape from [DrugCategoryBadge] per PRD Design Guidelines.
class StockStatusChip extends StatelessWidget {
  final String status;

  const StockStatusChip({super.key, required this.status});

  static ({Color bg, Color fg, IconData icon}) styleFor(
    String status,
    bool isDark,
  ) {
    switch (status) {
      case StockStatuses.aman:
        return (
          bg: isDark ? const Color(0xFF1B5E20) : const Color(0xFFE8F5E9),
          fg: isDark ? const Color(0xFFA5D6A7) : const Color(0xFF1B5E20),
          icon: Icons.check_circle_outline,
        );
      case StockStatuses.menipis:
        return (
          bg: isDark ? const Color(0xFFE65100) : const Color(0xFFFFF3E0),
          fg: isDark ? const Color(0xFFFFCC80) : const Color(0xFFE65100),
          icon: Icons.warning_amber_rounded,
        );
      case StockStatuses.habis:
      default:
        return (
          bg: isDark ? const Color(0xFFB71C1C) : const Color(0xFFFFEBEE),
          fg: isDark ? const Color(0xFFEF9A9A) : const Color(0xFFB71C1C),
          icon: Icons.error_outline,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = styleFor(status, isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: style.fg.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.fg),
          const SizedBox(width: 4),
          Text(
            'Stok $status',
            style: TextStyle(
              color: style.fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
