/// Achievement Service
///
/// Evaluates unlock conditions for all 23 achievements against aggregated
/// game data. Ported from `src/js/utils/achievements.js`.
///
/// Achievement definitions and data model live in `core/models/achievement.dart`.
/// This service contains the check logic (which is separate from data models
/// because Dart model classes cannot hold function references in const lists).

import 'package:sudoku_league/core/models/achievement.dart';

/// Checker function type: returns true if the achievement should unlock.
typedef AchievementChecker = bool Function(AchievementCheckData data);

/// Maps achievement id to its unlock condition.
///
/// Mirrors the `check` functions from the JS ACHIEVEMENTS array.
final Map<String, AchievementChecker> _checkers = {
  // --- Beginner (4) ---
  'firstWin': (d) => d.totalWins >= 1,
  'firstDaily': (d) => d.dailyCompleted >= 1,
  'firstPerfect': (d) => d.totalNoMistake >= 1,
  'firstTimeAttack': (d) => d.timeAttackWins >= 1,

  // --- Skill (6) ---
  'win10': (d) => d.totalWins >= 10,
  'win50': (d) => d.totalWins >= 50,
  'win100': (d) => d.totalWins >= 100,
  'perfect5': (d) => d.totalNoMistake >= 5,
  'perfect20': (d) => d.totalNoMistake >= 20,
  'hardClear': (d) => d.hardPlusWins >= 1,

  // --- Daily (5) ---
  'daily7': (d) => d.dailyCompleted >= 7,
  'daily30': (d) => d.dailyCompleted >= 30,
  'streak3': (d) => d.dailyStreak >= 3,
  'streak7': (d) => d.dailyStreak >= 7,
  'streak30': (d) => d.dailyStreak >= 30,

  // --- Challenge (8) ---
  'speedRun': (d) => d.bestTime > 0 && d.bestTime <= 300,
  'scoreKing': (d) => d.bestScore >= 10000,
  'allDifficulty': (d) => d.difficultiesWon >= 5,
  'bigBoard': (d) => d.bigBoardCleared,
  'marathon': (d) => d.totalPlayTime >= 36000,
  'streak_7': (d) => d.streakBest >= 7,
  'streak_30': (d) => d.streakBest >= 30,
  'streak_100': (d) => d.streakBest >= 100,
};

/// Service for checking and unlocking achievements.
class AchievementService {
  const AchievementService();

  /// Evaluate all achievements against the provided data.
  ///
  /// [data] contains aggregated stats from all game modes.
  /// [alreadyUnlocked] is the set of achievement ids that are already unlocked.
  ///
  /// Returns a list of [Achievement] objects that are newly unlocked.
  List<Achievement> checkAchievements({
    required AchievementCheckData data,
    required Set<String> alreadyUnlocked,
  }) {
    final newlyUnlocked = <Achievement>[];
    final now = DateTime.now().toUtc().toIso8601String();

    for (final def in AchievementDefinitions.all) {
      // Skip already unlocked
      if (alreadyUnlocked.contains(def.id)) continue;

      // Get the checker
      final checker = _checkers[def.id];
      if (checker == null) continue;

      try {
        if (checker(data)) {
          newlyUnlocked.add(Achievement(
            definition: def,
            unlockedAt: now,
          ));
        }
      } catch (_) {
        // Ignore individual check errors
      }
    }

    return newlyUnlocked;
  }

  /// Get the checker function for a specific achievement.
  ///
  /// Returns null if no checker is registered for the id.
  AchievementChecker? getChecker(String achievementId) {
    return _checkers[achievementId];
  }

  /// Build the full list of [Achievement] objects (locked + unlocked)
  /// from a set of unlocked ids with timestamps.
  ///
  /// [unlockedMap] maps achievement id to ISO unlock timestamp.
  List<Achievement> buildFullList(Map<String, String> unlockedMap) {
    return AchievementDefinitions.all.map((def) {
      return Achievement(
        definition: def,
        unlockedAt: unlockedMap[def.id],
      );
    }).toList();
  }

  /// Get achievements grouped by category.
  Map<String, List<Achievement>> groupByCategory(List<Achievement> achievements) {
    final map = <String, List<Achievement>>{};
    for (final cat in AchievementDefinitions.categories) {
      map[cat.key] = achievements.where((a) => a.category == cat.key).toList();
    }
    return map;
  }
}
