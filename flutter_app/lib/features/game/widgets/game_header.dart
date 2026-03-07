import 'package:flutter/material.dart';

import '../../../core/constants/game_constants.dart';
import '../../../core/theme/app_colors.dart';

/// Game header widget displaying timer, score, mistakes, and difficulty.
///
/// Uses a [Row] layout with evenly distributed info blocks.
/// Pure UI component — all values are passed in as props.
class GameHeader extends StatelessWidget {
  /// Elapsed game time in seconds.
  final int elapsedSeconds;

  /// Current score.
  final int score;

  /// Number of mistakes made.
  final int mistakes;

  /// Maximum allowed mistakes (0 = unlimited).
  final int maxMistakes;

  /// Difficulty key ('easy', 'normal', 'hard', 'expert', 'master').
  final String difficulty;

  /// Game variant key ('standard', 'diagonal', etc.).
  final String variant;

  /// Whether the game is currently paused.
  final bool isPaused;

  /// Called when the pause/play button is tapped.
  final VoidCallback? onPauseTap;

  const GameHeader({
    super.key,
    required this.elapsedSeconds,
    required this.score,
    required this.mistakes,
    this.maxMistakes = 3,
    required this.difficulty,
    this.variant = 'standard',
    this.isPaused = false,
    this.onPauseTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    final difficultyLabel =
        kDifficultyLabels[difficulty] ?? difficulty;
    final variantLabel =
        variant != 'standard' ? kVariantLabels[variant] : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Difficulty + Variant
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  difficultyLabel,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                if (variantLabel != null)
                  Text(
                    variantLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),

          // Mistakes
          _InfoBlock(
            icon: Icons.close_rounded,
            iconColor: mistakes > 0 ? colors.cellError : colors.textSecondary,
            value: maxMistakes > 0 ? '$mistakes/$maxMistakes' : '$mistakes',
            colors: colors,
          ),

          const SizedBox(width: 16),

          // Score
          _InfoBlock(
            icon: Icons.star_outline_rounded,
            iconColor: colors.primary,
            value: '$score',
            colors: colors,
          ),

          const SizedBox(width: 16),

          // Timer + pause button
          GestureDetector(
            onTap: onPauseTap,
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPaused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                  size: 20,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatTime(elapsedSeconds),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Format seconds into MM:SS or H:MM:SS.
  static String _formatTime(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}

/// Small icon + value info block used in the header row.
class _InfoBlock extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final AppColors colors;

  const _InfoBlock({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
