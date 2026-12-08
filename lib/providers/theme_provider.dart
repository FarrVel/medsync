import 'package:material_ui/material_ui.dart';

class ThemeProvider extends ChangeNotifier {
  // PRD FR-11: initial theme follows system setting and is not persisted in v1.0.
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  bool isDarkActive(Brightness platformBrightness) {
    if (_themeMode == ThemeMode.system) {
      return platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  void toggleTheme(Brightness platformBrightness) {
    final currentlyDark = isDarkActive(platformBrightness);
    _themeMode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
