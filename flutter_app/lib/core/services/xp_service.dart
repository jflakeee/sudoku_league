/// XP / Level Service
///
/// Business logic for XP calculation, level progression, and XP gain.
/// Ported from `src/js/utils/xp.js`.
///
/// Uses the models and constants from [UserXp], [XpMultipliers], [BaseXp],
/// and [MedianTimes] defined in `core/models/user_xp.dart`.

import 'package:sudoku_league/core/models/user_xp.dart' as xp_model;

// Re-export model types for convenience.
export 'package:sudoku_league/core/models/user_xp.dart'
    show UserXp, XpGainResult, LevelInfo, XpMultipliers, BaseXp, MedianTimes;

/// Stateless service for XP and level calculations.
class XPService {
  const XPService();

  /// Calculate XP earned for a completed game.
  ///
  /// Applies cumulative multipliers based on game conditions:
  /// - Time-attack mode: x1.5
  /// - Non-standard variant: x1.3
  /// - Large board (12x12: x1.2, 16x16: x1.5)
  /// - Perfect (0 mistakes): x1.5
  /// - Speed bonus (under median time): x1.2
  int calculateGameXP({
    required String difficulty,
    required String mode,
    required String variant,
    required int boardSize,
    required int mistakes,
    required int timeSeconds,
  }) {
    return xp_model.calculateGameXP(
      difficulty: difficulty,
      mode: mode,
      variant: variant,
      boardSize: boardSize,
      mistakes: mistakes,
      timeSeconds: timeSeconds,
    );
  }

  /// Derive level info from a total XP value.
  ///
  /// Returns [LevelInfo] containing level, current XP within level,
  /// XP needed for next level, and progress percentage.
  xp_model.LevelInfo getLevelInfo(int totalXP) {
    return xp_model.getLevelFromXP(totalXP);
  }

  /// Get the cumulative XP required to reach a given level.
  int xpForLevel(int level) {
    return xp_model.getXPForLevel(level);
  }

  /// Add earned XP to a [UserXp] and return the result.
  ///
  /// Returns an [XpGainResult] with level-up detection.
  xp_model.XpGainResult addXP(xp_model.UserXp current, int earnedXP) {
    return current.addXP(earnedXP);
  }

  /// Get the updated [UserXp] after adding earned XP.
  xp_model.UserXp applyXP(xp_model.UserXp current, int earnedXP) {
    return current.copyWith(totalXP: current.totalXP + earnedXP);
  }
}
