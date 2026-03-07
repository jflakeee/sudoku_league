import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'theme_constants.dart';

class AppTheme {
  static ThemeData buildTheme(String themeName, Brightness brightness) {
    final entry = themeMap[themeName] ?? themeMap['default']!;
    final colors = brightness == Brightness.light ? entry.$1 : entry.$2;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorSchemeSeed: colors.primary,
      scaffoldBackgroundColor: colors.bgMain,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: colors.cardBackground,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.surface,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.textSecondary,
      ),
      extensions: [colors],
    );
  }
}
