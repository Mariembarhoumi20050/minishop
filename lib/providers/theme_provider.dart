import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mode clair / sombre, gardé après la fermeture de l'app
class ThemeProvider extends ChangeNotifier {
  static const _key = 'dark_mode';

  ThemeMode _mode = ThemeMode.light;

  ThemeProvider() {
    _readSaved();
  }

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  void toggle() {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    _save();
  }

  Future<void> _readSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dark = prefs.getBool(_key) ?? false;
      _mode = dark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    } catch (e) {
      debugPrint('Thème non relu : $e');
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, isDark);
    } catch (e) {
      debugPrint('Thème non sauvegardé : $e');
    }
  }
}
