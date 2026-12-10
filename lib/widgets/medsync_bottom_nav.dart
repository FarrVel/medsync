import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../pages/dashboard_page.dart';

class MedSyncBottomNav extends StatelessWidget {
  final String currentRoute;

  const MedSyncBottomNav({
    super.key,
    required this.currentRoute,
  });

  void _navigate(BuildContext context, String targetRoute) {
    if (targetRoute == currentRoute) return;
    if (targetRoute == AppRoutes.dashboard) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.dashboard,
        (route) => false,
      );
    } else if (currentRoute == AppRoutes.dashboard) {
      Navigator.pushNamed(context, targetRoute);
    } else {
      Navigator.pushReplacementNamed(context, targetRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linkColor = MedSyncColors.linkOf(context);

    final tabs = [
      (label: 'Beranda', route: AppRoutes.dashboard),
      (label: 'Inventaris', route: AppRoutes.inventory),
      (label: 'Riwayat', route: AppRoutes.history),
    ];

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: tabs.map((tab) {
              final active = currentRoute == tab.route;
              return Expanded(
                child: InkWell(
                  onTap: () => _navigate(context, tab.route),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: active
                              ? MedSyncColors.tealPrimary
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active
                            ? linkColor
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
