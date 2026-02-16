// lib/core/theme/theme_controller.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeKey = 'theme_mode';

Future<ThemeMode> loadSavedThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  final value = prefs.getString(_themeKey);

  if (value == null) return ThemeMode.system;

  return ThemeMode.values.firstWhere(
    (mode) => mode.name == value,
    orElse: () => ThemeMode.system,
  );
}
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ThemeMode.system;
  }

  Future<void> _saveTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  void setSystem() {
    state = ThemeMode.system;
    _saveTheme(state);
  }

  void setLight() {
    state = ThemeMode.light;
    _saveTheme(state);
  }

  void setDark() {
    state = ThemeMode.dark;
    _saveTheme(state);
  }

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _saveTheme(state);
  }

  void cycle() {
    final values = ThemeMode.values;
    state = values[(state.index + 1) % values.length];
    _saveTheme(state);
  }

  void initialize(ThemeMode theme) {
    state = theme;
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
