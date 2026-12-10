import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/medicine.dart';
import 'pages/add_medicine_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/edit_medicine_page.dart';
import 'pages/history_page.dart';
import 'pages/inventory_page.dart';
import 'providers/medicine_provider.dart';
import 'providers/schedule_provider.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class MedSyncColors {
  static const Color tealPrimary = Color(0xFF00B8A7);
  static const Color onTealPrimary = Color(0xFF062B28);
  static const Color cyanTime = Color(0xFF0EBBCB);
  static const Color limeAccent = Color(0xFFD7DF23);
  static const Color onLimeAccent = Color(0xFF262B00);

  static const Color amanBgLight = Color(0xFFD5F3EF);
  static const Color amanFgLight = Color(0xFF00594F);

  static const Color lightBg = Color(0xFFF5F7F6);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightInk = Color(0xFF262625);
  static const Color lightMuted = Color(0xFF696866);
  static const Color lightLine = Color(0xFFE0E4E3);
  static const Color lightInputBorder = Color(0xFFD5DAD9);
  static const Color lightLink = Color(0xFF00756A);
  static const Color lightTrack = Color(0xFFEAEEED);

  static const Color darkBg = Color(0xFF1C1C1B);
  static const Color darkCard = Color(0xFF2A2A29);
  static const Color darkInk = Color(0xFFF4F6F5);
  static const Color darkMuted = Color(0xFFBDBCBA);
  static const Color darkLine = Color(0xFF454543);
  static const Color darkLink = Color(0xFF3FD6C6);
  static const Color darkTrack = Color(0xFF3A3A38);

  static Color linkOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkLink : lightLink;

  static Color trackOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTrack : lightTrack;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.instance.initialize(
    onNotificationTap: (_) {
      // Tapping a reminder opens Dashboard so user can confirm consumption (FR-12).
      appNavigatorKey.currentState?.popUntil((route) => route.isFirst);
    },
  );

  runApp(const MedSyncApp());
}

class MedSyncApp extends StatelessWidget {
  const MedSyncApp({super.key});

  static ThemeData buildLightTheme() {
    const colorScheme = ColorScheme.light(
      primary: MedSyncColors.tealPrimary,
      onPrimary: MedSyncColors.onTealPrimary,
      primaryContainer: MedSyncColors.amanBgLight,
      onPrimaryContainer: MedSyncColors.amanFgLight,
      secondary: MedSyncColors.cyanTime,
      onSecondary: MedSyncColors.onTealPrimary,
      secondaryContainer: Color(0xFFE3F7F4),
      onSecondaryContainer: MedSyncColors.onTealPrimary,
      tertiary: MedSyncColors.limeAccent,
      onTertiary: MedSyncColors.onLimeAccent,
      surface: MedSyncColors.lightCard,
      onSurface: MedSyncColors.lightInk,
      onSurfaceVariant: MedSyncColors.lightMuted,
      surfaceContainerHighest: MedSyncColors.lightTrack,
      outline: MedSyncColors.lightInputBorder,
      outlineVariant: MedSyncColors.lightLine,
      error: Color(0xFFB3261E),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Plus Jakarta Sans',
      scaffoldBackgroundColor: MedSyncColors.lightBg,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: MedSyncColors.lightBg,
        foregroundColor: MedSyncColors.lightInk,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: MedSyncColors.lightCard,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: MedSyncColors.limeAccent,
        foregroundColor: MedSyncColors.onLimeAccent,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  static ThemeData buildDarkTheme() {
    const colorScheme = ColorScheme.dark(
      primary: MedSyncColors.tealPrimary,
      onPrimary: MedSyncColors.onTealPrimary,
      primaryContainer: Color(0xFF0D3B36),
      onPrimaryContainer: Color(0xFF8FF3E8),
      secondary: MedSyncColors.cyanTime,
      onSecondary: MedSyncColors.onTealPrimary,
      secondaryContainer: Color(0xFF153C38),
      onSecondaryContainer: Color(0xFFD5F3EF),
      tertiary: MedSyncColors.limeAccent,
      onTertiary: MedSyncColors.onLimeAccent,
      surface: MedSyncColors.darkCard,
      onSurface: MedSyncColors.darkInk,
      onSurfaceVariant: MedSyncColors.darkMuted,
      surfaceContainerHighest: MedSyncColors.darkTrack,
      outline: MedSyncColors.darkLine,
      outlineVariant: MedSyncColors.darkLine,
      error: Color(0xFFE53935),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Plus Jakarta Sans',
      scaffoldBackgroundColor: MedSyncColors.darkBg,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: MedSyncColors.darkBg,
        foregroundColor: MedSyncColors.darkInk,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: MedSyncColors.darkCard,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: MedSyncColors.limeAccent,
        foregroundColor: MedSyncColors.onLimeAccent,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => MedicineProvider()..loadMedicines(),
        ),
        ChangeNotifierProvider(
          create: (_) => ScheduleProvider()..initializeAndRescheduleActive(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            navigatorKey: appNavigatorKey,
            title: 'MedSync',
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: themeProvider.themeMode,
            initialRoute: AppRoutes.dashboard,
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case AppRoutes.dashboard:
                  return PageRouteBuilder(
                    settings: settings,
                    pageBuilder: (_, _, _) => const DashboardPage(),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  );
                case AppRoutes.addMedicine:
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => const AddMedicinePage(),
                  );
                case AppRoutes.inventory:
                  return PageRouteBuilder(
                    settings: settings,
                    pageBuilder: (_, _, _) => const InventoryPage(),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  );
                case AppRoutes.editMedicine:
                  final medicine = settings.arguments as Medicine;
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => EditMedicinePage(medicine: medicine),
                  );
                case AppRoutes.history:
                  return PageRouteBuilder(
                    settings: settings,
                    pageBuilder: (_, _, _) => const HistoryPage(),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  );
                default:
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => const DashboardPage(),
                  );
              }
            },
          );
        },
      ),
    );
  }
}
