import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  static const String _themeKey = 'app_theme';
  static const String _languageKey = 'app_language';

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('tr', 'TR');

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;

  ThemeService() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // Tema yükle
    final themeIndex = prefs.getInt(_themeKey) ?? 2; // Varsayılan: sistem
    _themeMode = ThemeMode.values[themeIndex];

    // Dil yükle
    final languageCode = prefs.getString(_languageKey) ?? 'tr';
    _locale = Locale(languageCode, languageCode.toUpperCase());

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index);
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, locale.languageCode);
    notifyListeners();
  }

  void toggleTheme() {
    if (_themeMode == ThemeMode.light) {
      setThemeMode(ThemeMode.dark);
    } else if (_themeMode == ThemeMode.dark) {
      setThemeMode(ThemeMode.system);
    } else {
      setThemeMode(ThemeMode.light);
    }
  }
}