// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'app_theme_extension.dart';

class AppTheme {
  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        fontFamily: "Inter", 
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppThemeExtension.dark.bgPrimary,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6B7FFF),
          secondary: Color(0xFF4A7BA7),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          foregroundColor: Colors.white,
        ),
        extensions: const [AppThemeExtension.dark],
      );

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        fontFamily: "Inter", 
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppThemeExtension.light.bgPrimary,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6B7FFF),
          secondary: Color(0xFF4A7BA7),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          foregroundColor: Color(0xFF111827),
        ),
        extensions: const [AppThemeExtension.light],
      );
}
