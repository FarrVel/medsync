import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';

/// Circular badge representing Indonesian drug classification:
/// - Obat Bebas: Green circle (#2E7D32)
/// - Obat Bebas Terbatas: Blue circle (#1565C0)
/// - Obat Keras: Red circle (#C62828) with letter 'K'
class DrugCategoryBadge extends StatelessWidget {
  final String drugCategory;
  final bool showLabel;
  final double size;
  final bool showBorder;

  const DrugCategoryBadge({
    super.key,
    required this.drugCategory,
    this.showLabel = false,
    this.size = 22,
    this.showBorder = true,
  });

  static Color badgeColor(String drugCategory) {
    switch (drugCategory) {
      case DrugCategories.bebas:
        return const Color(0xFF2E7D32);
      case DrugCategories.bebasTerbatas:
        return const Color(0xFF1565C0);
      case DrugCategories.keras:
        return const Color(0xFFC62828);
      default:
        return const Color(0xFF00B8A7);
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
    final onSurface = Theme.of(context).colorScheme.onSurface;

    final circle = Semantics(
      label: 'Golongan $drugCategory',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: showBorder
              ? Border.all(
                  color: isKeras ? Colors.transparent : onSurface,
                  width: 1.5,
                )
              : null,
        ),
        child: isKeras
            ? Text(
                'K',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.52,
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
                  fontWeight: FontWeight.w700,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Rectangular text chip for stock status, visually distinct in shape from
/// [DrugCategoryBadge].
class StockStatusChip extends StatelessWidget {
  final String status;

  const StockStatusChip({super.key, required this.status});

  static ({Color bg, Color fg}) styleFor(String status, bool isDark) {
    switch (status) {
      case StockStatuses.aman:
        return (
          bg: isDark ? const Color(0xFF0D3B36) : const Color(0xFFD5F3EF),
          fg: isDark ? const Color(0xFF8FF3E8) : const Color(0xFF00594F),
        );
      case StockStatuses.menipis:
        return (
          bg: const Color(0xFFD7DF23),
          fg: const Color(0xFF262B00),
        );
      case StockStatuses.habis:
      default:
        return (
          bg: isDark ? const Color(0xFF5C1B1B) : const Color(0xFFFFEBEE),
          fg: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFB3261E),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = styleFor(status, isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: style.fg,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
