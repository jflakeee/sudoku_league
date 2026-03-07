import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Pause overlay that covers the board and shows a resume button.
///
/// Displayed when the game is paused — hides the board content
/// so the player cannot see the puzzle while paused.
class PauseOverlay extends StatelessWidget {
  /// Called when the player taps 'Resume' / '계속하기'.
  final VoidCallback? onResume;

  const PauseOverlay({
    super.key,
    this.onResume,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return Container(
      decoration: BoxDecoration(
        color: colors.bgMain.withOpacity(0.95),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pause icon
            Icon(
              Icons.pause_circle_outline_rounded,
              size: 72,
              color: colors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),

            // Paused text
            Text(
              '일시정지',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              '게임이 일시정지되었습니다',
              style: TextStyle(
                fontSize: 14,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),

            // Resume button
            FilledButton.icon(
              onPressed: onResume,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('계속하기'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
