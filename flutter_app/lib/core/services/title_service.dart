/// Title Service
///
/// Manages profile titles based on level and achievements.
/// Ported from `src/js/utils/titles.js`.
///
/// Title definitions live in `core/models/title_model.dart`.
/// This service provides the business logic for checking and
/// managing title unlocks.

import 'package:sudoku_league/core/models/title_model.dart';

/// Service for title management.
class TitleService {
  const TitleService();

  /// Check for newly unlocked titles based on current level and achievements.
  ///
  /// [level] - Current user level (1-99).
  /// [unlockedAchievements] - Set of unlocked achievement ids.
  /// [currentlyUnlockedTitleIds] - Set of already-unlocked title ids.
  ///
  /// Returns a list of [TitleDef] that are newly available.
  List<TitleDef> checkNewTitles({
    required int level,
    required Set<String> unlockedAchievements,
    required Set<String> currentlyUnlockedTitleIds,
  }) {
    final allAvailable = getAvailableTitles(
      level: level,
      unlockedAchievements: unlockedAchievements,
    );

    return allAvailable
        .where((t) => !currentlyUnlockedTitleIds.contains(t.id))
        .toList();
  }

  /// Get all titles that the user has unlocked.
  ///
  /// [level] - Current user level (1-99).
  /// [unlockedAchievements] - Set of unlocked achievement ids.
  ///
  /// A level-based title is unlocked when `level >= title.minLevel`.
  /// An achievement-based title is unlocked when the required achievement
  /// id is in [unlockedAchievements].
  List<TitleDef> getAvailableTitles({
    required int level,
    required Set<String> unlockedAchievements,
  }) {
    return TitleDefinitions.getUnlocked(level, unlockedAchievements);
  }

  /// Validate that an active title is actually unlocked.
  ///
  /// Returns the [activeTitleId] if it is unlocked, otherwise falls back
  /// to 'beginner'.
  String validateActiveTitle({
    required String activeTitleId,
    required int level,
    required Set<String> unlockedAchievements,
  }) {
    final available = getAvailableTitles(
      level: level,
      unlockedAchievements: unlockedAchievements,
    );
    final isUnlocked = available.any((t) => t.id == activeTitleId);
    return isUnlocked ? activeTitleId : 'beginner';
  }

  /// Get the label for a title by id.
  ///
  /// Returns '초보자' (beginner) if the title is not found.
  String getTitleLabel(String titleId) {
    final def = TitleDefinitions.findById(titleId);
    return def?.label ?? '초보자';
  }

  /// Get a [TitleDef] by id.
  TitleDef? getTitleDef(String titleId) {
    return TitleDefinitions.findById(titleId);
  }

  /// Get all 12 title definitions.
  List<TitleDef> getAllTitles() {
    return TitleDefinitions.all;
  }

  /// Get all level-based titles.
  List<TitleDef> getLevelBasedTitles() {
    return TitleDefinitions.levelBased;
  }

  /// Get all achievement-based titles.
  List<TitleDef> getAchievementBasedTitles() {
    return TitleDefinitions.achievementBased;
  }

  /// Build an updated [UserTitle] after checking for new unlocks.
  UserTitle updateUserTitle({
    required UserTitle currentTitle,
    required int level,
    required Set<String> unlockedAchievements,
  }) {
    final available = getAvailableTitles(
      level: level,
      unlockedAchievements: unlockedAchievements,
    );
    final availableIds = available.map((t) => t.id).toSet();

    // Merge newly unlocked ids
    final allUnlocked = {...currentTitle.unlockedTitleIds, ...availableIds};

    // Validate active title
    final validActive = availableIds.contains(currentTitle.activeTitleId)
        ? currentTitle.activeTitleId
        : 'beginner';

    return UserTitle(
      activeTitleId: validActive,
      unlockedTitleIds: allUnlocked.toList(),
    );
  }
}
