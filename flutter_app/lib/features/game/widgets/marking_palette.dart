import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_constants.dart' as theme_constants;

/// Marking color palette widget.
///
/// Shows 6 circular color buttons for cell color marking.
/// Only displayed when marking mode is active.
/// Tapping a color button calls [onColorTap] with the color index (1-6).
class MarkingPalette extends StatelessWidget {
  /// Currently selected marking color index (0 = none, 1-6 = color).
  final int selectedColorIndex;

  /// Whether the palette is visible (marking mode active).
  final bool isVisible;

  /// Called when the player taps a color button.
  /// Index 1-6 for colors, 0 to clear.
  final void Function(int colorIndex)? onColorTap;

  const MarkingPalette({
    super.key,
    this.selectedColorIndex = 0,
    this.isVisible = true,
    this.onColorTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: isVisible
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Clear button (eraser)
                  _ColorButton(
                    colorIndex: 0,
                    color: colors.surface,
                    isSelected: selectedColorIndex == 0,
                    borderColor: colors.gridLine,
                    onTap: () => onColorTap?.call(0),
                    child: Icon(
                      Icons.format_color_reset_rounded,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 6 color buttons
                  ...List.generate(6, (index) {
                    final colorIndex = index + 1;
                    final markingColor =
                        theme_constants.markingColors[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _ColorButton(
                        colorIndex: colorIndex,
                        color: markingColor,
                        isSelected: selectedColorIndex == colorIndex,
                        borderColor: colors.gridLineBold,
                        onTap: () => onColorTap?.call(colorIndex),
                      ),
                    );
                  }),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

/// A single circular color button in the marking palette.
class _ColorButton extends StatelessWidget {
  final int colorIndex;
  final Color color;
  final bool isSelected;
  final Color borderColor;
  final VoidCallback? onTap;
  final Widget? child;

  const _ColorButton({
    required this.colorIndex,
    required this.color,
    required this.isSelected,
    required this.borderColor,
    this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    const size = 36.0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? borderColor : borderColor.withOpacity(0.3),
            width: isSelected ? 3.0 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: child,
      ),
    );
  }
}
