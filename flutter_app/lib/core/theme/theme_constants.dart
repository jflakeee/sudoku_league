import 'package:flutter/material.dart';
import 'app_colors.dart';

// Default theme (Light)
const defaultLight = AppColors(
  primary: Color(0xFF4A90D9),
  primaryLight: Color(0xFF6BA3E0),
  primaryDark: Color(0xFF3A7BD5),
  textInput: Color(0xFF4A90D9),
  bgMain: Color(0xFFF5F7FA),
  cellSelected: Color(0xFFBBDEFB),
  cellHighlight: Color(0xFFE3F2FD),
  cellSameNumber: Color(0xFF90CAF9),
  highlightSame: Color(0x1F4A90D9),
  completeGradientStart: Color(0xFF4A90D9),
  completeGradientEnd: Color(0xFF6BA3E0),
  cellGiven: Color(0xFF212121),
  cellError: Color(0xFFE53935),
  gridLine: Color(0xFFBDBDBD),
  gridLineBold: Color(0xFF424242),
  noteText: Color(0xFF757575),
  textPrimary: Color(0xFF212121),
  textSecondary: Color(0xFF757575),
  surface: Color(0xFFFFFFFF),
  cardBackground: Color(0xFFFFFFFF),
);

// Default theme (Dark)
const defaultDark = AppColors(
  primary: Color(0xFF6BA3E0),
  primaryLight: Color(0xFF90CAF9),
  primaryDark: Color(0xFF4A90D9),
  textInput: Color(0xFF90CAF9),
  bgMain: Color(0xFF121212),
  cellSelected: Color(0x4D6BA3E0),
  cellHighlight: Color(0x1A6BA3E0),
  cellSameNumber: Color(0x336BA3E0),
  highlightSame: Color(0x1F6BA3E0),
  completeGradientStart: Color(0xFF3A7BD5),
  completeGradientEnd: Color(0xFF6BA3E0),
  cellGiven: Color(0xFFE0E0E0),
  cellError: Color(0xFFEF5350),
  gridLine: Color(0xFF424242),
  gridLineBold: Color(0xFFBDBDBD),
  noteText: Color(0xFF9E9E9E),
  textPrimary: Color(0xFFE0E0E0),
  textSecondary: Color(0xFF9E9E9E),
  surface: Color(0xFF1E1E1E),
  cardBackground: Color(0xFF2C2C2C),
);

// Ocean theme
const oceanLight = AppColors(
  primary: Color(0xFF0097A7),
  primaryLight: Color(0xFF26C6DA),
  primaryDark: Color(0xFF00838F),
  textInput: Color(0xFF0097A7),
  bgMain: Color(0xFFE0F7FA),
  cellSelected: Color(0xFFB2EBF2),
  cellHighlight: Color(0xFFE0F7FA),
  cellSameNumber: Color(0xFF80DEEA),
  highlightSame: Color(0x1F0097A7),
  completeGradientStart: Color(0xFF0097A7),
  completeGradientEnd: Color(0xFF26C6DA),
  cellGiven: Color(0xFF212121),
  cellError: Color(0xFFE53935),
  gridLine: Color(0xFFBDBDBD),
  gridLineBold: Color(0xFF424242),
  noteText: Color(0xFF757575),
  textPrimary: Color(0xFF212121),
  textSecondary: Color(0xFF757575),
  surface: Color(0xFFFFFFFF),
  cardBackground: Color(0xFFFFFFFF),
);

const oceanDark = AppColors(
  primary: Color(0xFF26C6DA),
  primaryLight: Color(0xFF4DD0E1),
  primaryDark: Color(0xFF0097A7),
  textInput: Color(0xFF4DD0E1),
  bgMain: Color(0xFF121212),
  cellSelected: Color(0x4D26C6DA),
  cellHighlight: Color(0x1A26C6DA),
  cellSameNumber: Color(0x3326C6DA),
  highlightSame: Color(0x1F26C6DA),
  completeGradientStart: Color(0xFF00838F),
  completeGradientEnd: Color(0xFF26C6DA),
  cellGiven: Color(0xFFE0E0E0),
  cellError: Color(0xFFEF5350),
  gridLine: Color(0xFF424242),
  gridLineBold: Color(0xFFBDBDBD),
  noteText: Color(0xFF9E9E9E),
  textPrimary: Color(0xFFE0E0E0),
  textSecondary: Color(0xFF9E9E9E),
  surface: Color(0xFF1E1E1E),
  cardBackground: Color(0xFF2C2C2C),
);

// Forest theme
const forestLight = AppColors(
  primary: Color(0xFF43A047),
  primaryLight: Color(0xFF66BB6A),
  primaryDark: Color(0xFF2E7D32),
  textInput: Color(0xFF43A047),
  bgMain: Color(0xFFE8F5E9),
  cellSelected: Color(0xFFC8E6C9),
  cellHighlight: Color(0xFFE8F5E9),
  cellSameNumber: Color(0xFFA5D6A7),
  highlightSame: Color(0x1F43A047),
  completeGradientStart: Color(0xFF43A047),
  completeGradientEnd: Color(0xFF66BB6A),
  cellGiven: Color(0xFF212121),
  cellError: Color(0xFFE53935),
  gridLine: Color(0xFFBDBDBD),
  gridLineBold: Color(0xFF424242),
  noteText: Color(0xFF757575),
  textPrimary: Color(0xFF212121),
  textSecondary: Color(0xFF757575),
  surface: Color(0xFFFFFFFF),
  cardBackground: Color(0xFFFFFFFF),
);

const forestDark = AppColors(
  primary: Color(0xFF66BB6A),
  primaryLight: Color(0xFF81C784),
  primaryDark: Color(0xFF43A047),
  textInput: Color(0xFF81C784),
  bgMain: Color(0xFF121212),
  cellSelected: Color(0x4D66BB6A),
  cellHighlight: Color(0x1A66BB6A),
  cellSameNumber: Color(0x3366BB6A),
  highlightSame: Color(0x1F66BB6A),
  completeGradientStart: Color(0xFF2E7D32),
  completeGradientEnd: Color(0xFF66BB6A),
  cellGiven: Color(0xFFE0E0E0),
  cellError: Color(0xFFEF5350),
  gridLine: Color(0xFF424242),
  gridLineBold: Color(0xFFBDBDBD),
  noteText: Color(0xFF9E9E9E),
  textPrimary: Color(0xFFE0E0E0),
  textSecondary: Color(0xFF9E9E9E),
  surface: Color(0xFF1E1E1E),
  cardBackground: Color(0xFF2C2C2C),
);

// Sunset theme
const sunsetLight = AppColors(
  primary: Color(0xFFFF6D00),
  primaryLight: Color(0xFFFFA040),
  primaryDark: Color(0xFFE65100),
  textInput: Color(0xFFFF6D00),
  bgMain: Color(0xFFFFF3E0),
  cellSelected: Color(0xFFFFE0B2),
  cellHighlight: Color(0xFFFFF3E0),
  cellSameNumber: Color(0xFFFFCC80),
  highlightSame: Color(0x1FFF6D00),
  completeGradientStart: Color(0xFFFF6D00),
  completeGradientEnd: Color(0xFFFFA040),
  cellGiven: Color(0xFF212121),
  cellError: Color(0xFFE53935),
  gridLine: Color(0xFFBDBDBD),
  gridLineBold: Color(0xFF424242),
  noteText: Color(0xFF757575),
  textPrimary: Color(0xFF212121),
  textSecondary: Color(0xFF757575),
  surface: Color(0xFFFFFFFF),
  cardBackground: Color(0xFFFFFFFF),
);

const sunsetDark = AppColors(
  primary: Color(0xFFFFA040),
  primaryLight: Color(0xFFFFB74D),
  primaryDark: Color(0xFFFF6D00),
  textInput: Color(0xFFFFB74D),
  bgMain: Color(0xFF121212),
  cellSelected: Color(0x4DFFA040),
  cellHighlight: Color(0x1AFFA040),
  cellSameNumber: Color(0x33FFA040),
  highlightSame: Color(0x1FFFA040),
  completeGradientStart: Color(0xFFE65100),
  completeGradientEnd: Color(0xFFFFA040),
  cellGiven: Color(0xFFE0E0E0),
  cellError: Color(0xFFEF5350),
  gridLine: Color(0xFF424242),
  gridLineBold: Color(0xFFBDBDBD),
  noteText: Color(0xFF9E9E9E),
  textPrimary: Color(0xFFE0E0E0),
  textSecondary: Color(0xFF9E9E9E),
  surface: Color(0xFF1E1E1E),
  cardBackground: Color(0xFF2C2C2C),
);

// Lavender theme
const lavenderLight = AppColors(
  primary: Color(0xFF7E57C2),
  primaryLight: Color(0xFFB388FF),
  primaryDark: Color(0xFF5E35B1),
  textInput: Color(0xFF7E57C2),
  bgMain: Color(0xFFEDE7F6),
  cellSelected: Color(0xFFD1C4E9),
  cellHighlight: Color(0xFFEDE7F6),
  cellSameNumber: Color(0xFFB39DDB),
  highlightSame: Color(0x1F7E57C2),
  completeGradientStart: Color(0xFF7E57C2),
  completeGradientEnd: Color(0xFFB388FF),
  cellGiven: Color(0xFF212121),
  cellError: Color(0xFFE53935),
  gridLine: Color(0xFFBDBDBD),
  gridLineBold: Color(0xFF424242),
  noteText: Color(0xFF757575),
  textPrimary: Color(0xFF212121),
  textSecondary: Color(0xFF757575),
  surface: Color(0xFFFFFFFF),
  cardBackground: Color(0xFFFFFFFF),
);

const lavenderDark = AppColors(
  primary: Color(0xFFB388FF),
  primaryLight: Color(0xFFCE93D8),
  primaryDark: Color(0xFF7E57C2),
  textInput: Color(0xFFCE93D8),
  bgMain: Color(0xFF121212),
  cellSelected: Color(0x4DB388FF),
  cellHighlight: Color(0x1AB388FF),
  cellSameNumber: Color(0x33B388FF),
  highlightSame: Color(0x1FB388FF),
  completeGradientStart: Color(0xFF5E35B1),
  completeGradientEnd: Color(0xFFB388FF),
  cellGiven: Color(0xFFE0E0E0),
  cellError: Color(0xFFEF5350),
  gridLine: Color(0xFF424242),
  gridLineBold: Color(0xFFBDBDBD),
  noteText: Color(0xFF9E9E9E),
  textPrimary: Color(0xFFE0E0E0),
  textSecondary: Color(0xFF9E9E9E),
  surface: Color(0xFF1E1E1E),
  cardBackground: Color(0xFF2C2C2C),
);

// Rose theme
const roseLight = AppColors(
  primary: Color(0xFFE91E63),
  primaryLight: Color(0xFFF48FB1),
  primaryDark: Color(0xFFC2185B),
  textInput: Color(0xFFE91E63),
  bgMain: Color(0xFFFCE4EC),
  cellSelected: Color(0xFFF8BBD0),
  cellHighlight: Color(0xFFFCE4EC),
  cellSameNumber: Color(0xFFF48FB1),
  highlightSame: Color(0x1FE91E63),
  completeGradientStart: Color(0xFFE91E63),
  completeGradientEnd: Color(0xFFF48FB1),
  cellGiven: Color(0xFF212121),
  cellError: Color(0xFFE53935),
  gridLine: Color(0xFFBDBDBD),
  gridLineBold: Color(0xFF424242),
  noteText: Color(0xFF757575),
  textPrimary: Color(0xFF212121),
  textSecondary: Color(0xFF757575),
  surface: Color(0xFFFFFFFF),
  cardBackground: Color(0xFFFFFFFF),
);

const roseDark = AppColors(
  primary: Color(0xFFF48FB1),
  primaryLight: Color(0xFFF8BBD0),
  primaryDark: Color(0xFFE91E63),
  textInput: Color(0xFFF8BBD0),
  bgMain: Color(0xFF121212),
  cellSelected: Color(0x4DF48FB1),
  cellHighlight: Color(0x1AF48FB1),
  cellSameNumber: Color(0x33F48FB1),
  highlightSame: Color(0x1FF48FB1),
  completeGradientStart: Color(0xFFC2185B),
  completeGradientEnd: Color(0xFFF48FB1),
  cellGiven: Color(0xFFE0E0E0),
  cellError: Color(0xFFEF5350),
  gridLine: Color(0xFF424242),
  gridLineBold: Color(0xFFBDBDBD),
  noteText: Color(0xFF9E9E9E),
  textPrimary: Color(0xFFE0E0E0),
  textSecondary: Color(0xFF9E9E9E),
  surface: Color(0xFF1E1E1E),
  cardBackground: Color(0xFF2C2C2C),
);

// Theme name → (light, dark) AppColors mapping
const Map<String, (AppColors, AppColors)> themeMap = {
  'default': (defaultLight, defaultDark),
  'ocean': (oceanLight, oceanDark),
  'forest': (forestLight, forestDark),
  'sunset': (sunsetLight, sunsetDark),
  'lavender': (lavenderLight, lavenderDark),
  'rose': (roseLight, roseDark),
};

// Available theme names
const List<String> themeNames = ['default', 'ocean', 'forest', 'sunset', 'lavender', 'rose'];

// Marking colors (6 colors)
const List<Color> markingColors = [
  Color(0xFFFFCDD2), // red
  Color(0xFFFFF9C4), // yellow
  Color(0xFFC8E6C9), // green
  Color(0xFFBBDEFB), // blue
  Color(0xFFE1BEE7), // purple
  Color(0xFFFFE0B2), // orange
];
