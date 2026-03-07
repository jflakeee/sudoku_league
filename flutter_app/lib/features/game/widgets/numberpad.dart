import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Number pad widget for digit input.
///
/// Displays 1..N buttons dynamically based on [boardSize].
/// Buttons for fully-placed digits (count == boardSize) are visually
/// faded out with reduced opacity. Uses [Wrap] for flexible layout.
class NumberpadWidget extends StatelessWidget {
  /// Board dimension (determines the range 1..boardSize).
  final int boardSize;

  /// Map of digit -> count of that digit on the board.
  /// Used to fade out completed numbers.
  final Map<int, int> numberCounts;

  /// Currently highlighted/active number (e.g. selected cell's value).
  final int? activeNumber;

  /// Currently locked number in number-first mode.
  final int? lockedNumber;

  /// Called when the player taps a number button.
  final void Function(int number)? onNumberTap;

  const NumberpadWidget({
    super.key,
    required this.boardSize,
    this.numberCounts = const {},
    this.activeNumber,
    this.lockedNumber,
    this.onNumberTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return Semantics(
      label: '숫자패드',
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: List.generate(boardSize, (index) {
          final number = index + 1;
          final count = numberCounts[number] ?? 0;
          final isCompleted = count >= boardSize;
          final isActive = activeNumber == number;
          final isLocked = lockedNumber == number;

          return _NumberButton(
            number: number,
            boardSize: boardSize,
            isCompleted: isCompleted,
            isActive: isActive,
            isLocked: isLocked,
            colors: colors,
            onTap: isCompleted ? null : () => onNumberTap?.call(number),
          );
        }),
      ),
    );
  }
}

/// A single number button in the pad.
class _NumberButton extends StatelessWidget {
  final int number;
  final int boardSize;
  final bool isCompleted;
  final bool isActive;
  final bool isLocked;
  final AppColors colors;
  final VoidCallback? onTap;

  const _NumberButton({
    required this.number,
    required this.boardSize,
    required this.isCompleted,
    required this.isActive,
    required this.isLocked,
    required this.colors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Button size adapts to board size
    final buttonSize = boardSize <= 9 ? 48.0 : 40.0;
    final fontSize = boardSize <= 9 ? 22.0 : 18.0;

    // Display string (A-G for 10-16)
    final label = number <= 9
        ? '$number'
        : String.fromCharCode('A'.codeUnitAt(0) + number - 10);

    return Semantics(
      label: '숫자 $number',
      button: true,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isCompleted ? 0.3 : 1.0,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: buttonSize,
            height: buttonSize,
            decoration: BoxDecoration(
              color: isLocked
                  ? colors.primary
                  : isActive
                      ? colors.primaryLight.withOpacity(0.3)
                      : colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isActive || isLocked
                    ? colors.primary
                    : colors.gridLine,
                width: isActive || isLocked ? 2.0 : 1.0,
              ),
              boxShadow: [
                if (!isCompleted)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
              ],
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: isLocked
                      ? colors.surface
                      : isActive
                          ? colors.primary
                          : colors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
