import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  static const String _storageKey = 'rockpizza_dark_mode';

  bool _darkMode = false;
  bool get darkMode => _darkMode;
  String get buttonText => _darkMode ? 'Light Mode' : 'Dark Mode';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _darkMode = prefs.getBool(_storageKey) ?? false;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setDarkMode(bool enabled) async {
    if (_darkMode == enabled) return;
    _darkMode = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_storageKey, enabled);
    } catch (_) {}
  }

  Future<void> toggleTheme() => setDarkMode(!_darkMode);
}
