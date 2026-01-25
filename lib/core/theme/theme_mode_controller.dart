import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeController, ThemeMode>(
  (ref) => ThemeModeController()..load(),
);

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController() : super(ThemeMode.system);

  static const _key = 'theme_mode';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_key);

    if (v == 'light') {
      state = ThemeMode.light;
    } else if (v == 'dark')
      state = ThemeMode.dark;
    else
      state = ThemeMode.system;
  }

  Future<void> _save(String v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, v);
  }

  Future<void> setLight() async {
    state = ThemeMode.light;
    await _save('light');
  }

  Future<void> setDark() async {
    state = ThemeMode.dark;
    await _save('dark');
  }

  Future<void> setSystem() async {
    state = ThemeMode.system;
    await _save('system');
  }
}
