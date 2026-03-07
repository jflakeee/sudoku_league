/// Title / profile title system models.
///
/// Titles are unlocked based on level (from XP) or achievement unlocks.
/// Mirrors the web app's TITLES array from utils/titles.js.

/// A title that can be displayed on the user's profile.
class TitleDef {
  /// Unique identifier.
  final String id;

  /// Display label (Korean).
  final String label;

  /// Description text.
  final String description;

  /// Minimum level required to unlock (null for achievement-based titles).
  final int? minLevel;

  /// Achievement id required to unlock (null for level-based titles).
  final String? requiresAchievement;

  const TitleDef({
    required this.id,
    required this.label,
    required this.description,
    this.minLevel,
    this.requiresAchievement,
  });

  /// Whether this is a level-based title.
  bool get isLevelBased => minLevel != null;

  /// Whether this is an achievement-based title.
  bool get isAchievementBased => requiresAchievement != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'description': description,
        if (minLevel != null) 'minLevel': minLevel,
        if (requiresAchievement != null) 'requires': requiresAchievement,
      };

  factory TitleDef.fromJson(Map<String, dynamic> json) {
    return TitleDef(
      id: json['id'] as String,
      label: json['label'] as String,
      description: json['description'] as String? ?? '',
      minLevel: json['minLevel'] as int?,
      requiresAchievement: json['requires'] as String?,
    );
  }

  @override
  String toString() => 'TitleDef($id, "$label")';
}

/// User's title state.
class UserTitle {
  /// Currently active title id.
  final String activeTitleId;

  /// List of unlocked title ids.
  final List<String> unlockedTitleIds;

  const UserTitle({
    this.activeTitleId = 'beginner',
    this.unlockedTitleIds = const ['beginner'],
  });

  UserTitle copyWith({
    String? activeTitleId,
    List<String>? unlockedTitleIds,
  }) {
    return UserTitle(
      activeTitleId: activeTitleId ?? this.activeTitleId,
      unlockedTitleIds: unlockedTitleIds ?? this.unlockedTitleIds,
    );
  }

  /// Get the active title definition.
  TitleDef get activeTitleDef {
    return TitleDefinitions.findById(activeTitleId) ??
        TitleDefinitions.all.first;
  }

  /// Get the active title label.
  String get activeTitleLabel => activeTitleDef.label;

  Map<String, dynamic> toJson() => {
        'activeTitleId': activeTitleId,
        'unlockedTitleIds': unlockedTitleIds,
      };

  factory UserTitle.fromJson(Map<String, dynamic> json) {
    return UserTitle(
      activeTitleId: json['activeTitleId'] as String? ?? 'beginner',
      unlockedTitleIds: (json['unlockedTitleIds'] as List<dynamic>?)
              ?.cast<String>() ??
          const ['beginner'],
    );
  }
}

/// All title definitions from the web app.
class TitleDefinitions {
  static const List<TitleDef> all = [
    // Level-based titles
    TitleDef(id: 'beginner', label: '초보자', minLevel: 1, description: '스도쿠의 세계에 오신 것을 환영합니다'),
    TitleDef(id: 'apprentice', label: '견습생', minLevel: 5, description: '기초를 다지는 중'),
    TitleDef(id: 'solver', label: '풀이사', minLevel: 10, description: '꾸준히 퍼즐을 풀고 있습니다'),
    TitleDef(id: 'enthusiast', label: '매니아', minLevel: 20, description: '스도쿠에 빠져들고 있습니다'),
    TitleDef(id: 'expert', label: '전문가', minLevel: 30, description: '전문적인 실력을 갖추었습니다'),
    TitleDef(id: 'master', label: '마스터', minLevel: 50, description: '스도쿠의 달인'),
    TitleDef(id: 'grandmaster', label: '그랜드마스터', minLevel: 75, description: '최고의 경지에 도달했습니다'),
    TitleDef(id: 'legend', label: '전설', minLevel: 99, description: '스도쿠 전설'),

    // Achievement-based titles
    TitleDef(id: 'streak_master', label: '꾸준왕', requiresAchievement: 'streak_30', description: '30일 연속 플레이'),
    TitleDef(id: 'speed_demon', label: '스피드러너', requiresAchievement: 'speedRun', description: '빠른 풀이의 달인'),
    TitleDef(id: 'perfectionist', label: '완벽주의자', requiresAchievement: 'perfect20', description: '실수 없는 풀이의 장인'),
    TitleDef(id: 'all_rounder', label: '올라운더', requiresAchievement: 'allDifficulty', description: '모든 난이도 클리어'),
  ];

  /// Find a title definition by id.
  static TitleDef? findById(String id) {
    for (final def in all) {
      if (def.id == id) return def;
    }
    return null;
  }

  /// Get level-based titles.
  static List<TitleDef> get levelBased =>
      all.where((t) => t.isLevelBased).toList();

  /// Get achievement-based titles.
  static List<TitleDef> get achievementBased =>
      all.where((t) => t.isAchievementBased).toList();

  /// Get titles unlocked for a given level and set of unlocked achievement ids.
  static List<TitleDef> getUnlocked(
    int level,
    Set<String> unlockedAchievements,
  ) {
    return all.where((t) {
      if (t.minLevel != null && level >= t.minLevel!) return true;
      if (t.requiresAchievement != null &&
          unlockedAchievements.contains(t.requiresAchievement)) {
        return true;
      }
      return false;
    }).toList();
  }
}
