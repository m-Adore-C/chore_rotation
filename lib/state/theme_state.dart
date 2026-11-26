import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers System / Light / Dark on the phone.
class ThemeState extends ChangeNotifier {
  ThemeMode mode = ThemeMode.system;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('themeMode');
      mode = ThemeMode.values.firstWhere(
        (m) => m.name == saved,
        orElse: () => ThemeMode.system,
      );
      notifyListeners();
    } catch (_) {
      // Keep the default if storage is unavailable.
    }
  }

  Future<void> setMode(ThemeMode m) async {
    mode = m;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeMode', m.name);
    } catch (_) {}
  }
}
