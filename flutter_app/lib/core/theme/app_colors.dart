import 'package:flutter/material.dart';

class AppColors extends ThemeExtension<AppColors> {
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color textInput;
  final Color bgMain;
  final Color cellSelected;
  final Color cellHighlight;
  final Color cellSameNumber;
  final Color highlightSame;
  final Color completeGradientStart;
  final Color completeGradientEnd;
  final Color cellGiven;
  final Color cellError;
  final Color gridLine;
  final Color gridLineBold;
  final Color noteText;
  final Color textPrimary;
  final Color textSecondary;
  final Color surface;
  final Color cardBackground;

  const AppColors({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.textInput,
    required this.bgMain,
    required this.cellSelected,
    required this.cellHighlight,
    required this.cellSameNumber,
    required this.highlightSame,
    required this.completeGradientStart,
    required this.completeGradientEnd,
    required this.cellGiven,
    required this.cellError,
    required this.gridLine,
    required this.gridLineBold,
    required this.noteText,
    required this.textPrimary,
    required this.textSecondary,
    required this.surface,
    required this.cardBackground,
  });

  @override
  AppColors copyWith({
    Color? primary,
    Color? primaryLight,
    Color? primaryDark,
    Color? textInput,
    Color? bgMain,
    Color? cellSelected,
    Color? cellHighlight,
    Color? cellSameNumber,
    Color? highlightSame,
    Color? completeGradientStart,
    Color? completeGradientEnd,
    Color? cellGiven,
    Color? cellError,
    Color? gridLine,
    Color? gridLineBold,
    Color? noteText,
    Color? textPrimary,
    Color? textSecondary,
    Color? surface,
    Color? cardBackground,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryDark: primaryDark ?? this.primaryDark,
      textInput: textInput ?? this.textInput,
      bgMain: bgMain ?? this.bgMain,
      cellSelected: cellSelected ?? this.cellSelected,
      cellHighlight: cellHighlight ?? this.cellHighlight,
      cellSameNumber: cellSameNumber ?? this.cellSameNumber,
      highlightSame: highlightSame ?? this.highlightSame,
      completeGradientStart: completeGradientStart ?? this.completeGradientStart,
      completeGradientEnd: completeGradientEnd ?? this.completeGradientEnd,
      cellGiven: cellGiven ?? this.cellGiven,
      cellError: cellError ?? this.cellError,
      gridLine: gridLine ?? this.gridLine,
      gridLineBold: gridLineBold ?? this.gridLineBold,
      noteText: noteText ?? this.noteText,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      surface: surface ?? this.surface,
      cardBackground: cardBackground ?? this.cardBackground,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      textInput: Color.lerp(textInput, other.textInput, t)!,
      bgMain: Color.lerp(bgMain, other.bgMain, t)!,
      cellSelected: Color.lerp(cellSelected, other.cellSelected, t)!,
      cellHighlight: Color.lerp(cellHighlight, other.cellHighlight, t)!,
      cellSameNumber: Color.lerp(cellSameNumber, other.cellSameNumber, t)!,
      highlightSame: Color.lerp(highlightSame, other.highlightSame, t)!,
      completeGradientStart: Color.lerp(completeGradientStart, other.completeGradientStart, t)!,
      completeGradientEnd: Color.lerp(completeGradientEnd, other.completeGradientEnd, t)!,
      cellGiven: Color.lerp(cellGiven, other.cellGiven, t)!,
      cellError: Color.lerp(cellError, other.cellError, t)!,
      gridLine: Color.lerp(gridLine, other.gridLine, t)!,
      gridLineBold: Color.lerp(gridLineBold, other.gridLineBold, t)!,
      noteText: Color.lerp(noteText, other.noteText, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
    );
  }
}
