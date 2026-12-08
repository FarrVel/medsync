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
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: const Color(0xFFF4F7F7),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
    );
  }

  static ThemeData buildDarkTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: const Color(0xFF121616),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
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
                  return MaterialPageRoute(
                    builder: (_) => const DashboardPage(),
                  );
                case AppRoutes.addMedicine:
                  return MaterialPageRoute(
                    builder: (_) => const AddMedicinePage(),
                  );
                case AppRoutes.inventory:
                  return MaterialPageRoute(
                    builder: (_) => const InventoryPage(),
                  );
                case AppRoutes.editMedicine:
                  final medicine = settings.arguments as Medicine;
                  return MaterialPageRoute(
                    builder: (_) => EditMedicinePage(medicine: medicine),
                  );
                case AppRoutes.history:
                  return MaterialPageRoute(
                    builder: (_) => const HistoryPage(),
                  );
                default:
                  return MaterialPageRoute(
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
