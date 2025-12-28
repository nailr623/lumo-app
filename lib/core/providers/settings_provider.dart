import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class SettingsProvider extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool _isInitialized = false;

  static const String _keyLocale = 'lumo_locale';
  static const String _keyTheme = 'lumo_theme_mode';
  static const String _keyOfflineAI = 'lumo_offline_ai';

  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.system;
  bool _offlineAI = false;

  bool get isInitialized => _isInitialized;
  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get offlineAI => _offlineAI;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();

    // 1. Locale Init: Storage -> System -> Fallback (EN)
    String? storedLocale = _prefs.getString(_keyLocale);
    if (storedLocale != null) {
      _locale = Locale(storedLocale);
    } else {
      try {
        String systemLocale = Platform.localeName.split('_')[0];
        // List of all supported codes
        const supported = [
          'en',
          'tr',
          'es',
          'fr',
          'de',
          'it',
          'pt',
          'ru',
          'ja',
          'zh',
          'ar',
        ];

        if (supported.contains(systemLocale)) {
          _locale = Locale(systemLocale);
        } else {
          _locale = const Locale('en');
        }
      } catch (e) {
        _locale = const Locale('en');
      }
    }

    // 2. Theme Init
    String? storedTheme = _prefs.getString(_keyTheme);
    _themeMode = ThemeMode.values.firstWhere(
      (e) => e.toString() == storedTheme,
      orElse: () => ThemeMode.system,
    );

    // 3. Offline AI Init
    _offlineAI = _prefs.getBool(_keyOfflineAI) ?? false;

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setLocale(String langCode) async {
    if (_locale.languageCode == langCode) return;
    _locale = Locale(langCode);
    notifyListeners(); // Notify immediately for instant UI response
    await _prefs.setString(_keyLocale, langCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _prefs.setString(_keyTheme, mode.toString());
    notifyListeners();
  }

  Future<void> toggleOfflineAI(bool value) async {
    if (_offlineAI == value) return;
    _offlineAI = value;
    await _prefs.setBool(_keyOfflineAI, value);
    notifyListeners();
  }

  Future<void> clearAllData() async {
    await _prefs.clear();
    await load();
  }
}
