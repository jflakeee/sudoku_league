/// Achievement system models.
///
/// Mirrors the web app's ACHIEVEMENTS and ACHIEVEMENT_CATEGORIES from
/// utils/achievements.js.

/// Achievement category.
class AchievementCategory {
  final String key;
  final String label;

  const AchievementCategory({required this.key, required this.label});

  Map<String, dynamic> toJson() => {'key': key, 'label': label};

  factory AchievementCategory.fromJson(Map<String, dynamic> json) {
    return AchievementCategory(
      key: json['key'] as String,
      label: json['label'] as String,
    );
  }
}

/// Definition of a single achievement.
class AchievementDef {
  /// Unique identifier (e.g. 'firstWin', 'win10').
  final String id;

  /// Category key (e.g. 'beginner', 'skill', 'daily', 'challenge').
  final String category;

  /// Emoji icon string.
  final String icon;

  /// Display title.
  final String title;

  /// Description text.
  final String desc;

  const AchievementDef({
    required this.id,
    required this.category,
    required this.icon,
    required this.title,
    required this.desc,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'icon': icon,
        'title': title,
        'desc': desc,
      };

  factory AchievementDef.fromJson(Map<String, dynamic> json) {
    return AchievementDef(
      id: json['id'] as String,
      category: json['category'] as String,
      icon: json['icon'] as String,
      title: json['title'] as String,
      desc: json['desc'] as String,
    );
  }
}

/// User's achievement unlock state.
class Achievement {
  /// The achievement definition.
  final AchievementDef definition;

  /// ISO timestamp when unlocked, or null if still locked.
  final String? unlockedAt;

  const Achievement({required this.definition, this.unlockedAt});

  bool get isUnlocked => unlockedAt != null;
  String get id => definition.id;
  String get category => definition.category;
  String get icon => definition.icon;
  String get title => definition.title;
  String get desc => definition.desc;

  Achievement copyWith({AchievementDef? definition, String? unlockedAt}) {
    return Achievement(
      definition: definition ?? this.definition,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  /// Unlock this achievement with current timestamp.
  Achievement unlock() {
    return Achievement(
      definition: definition,
      unlockedAt: DateTime.now().toUtc().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'definition': definition.toJson(),
        'unlockedAt': unlockedAt,
      };

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      definition:
          AchievementDef.fromJson(json['definition'] as Map<String, dynamic>),
      unlockedAt: json['unlockedAt'] as String?,
    );
  }

  @override
  String toString() =>
      'Achievement(${definition.id}, unlocked=$isUnlocked)';
}

/// Data gathered for achievement condition evaluation.
///
/// Aggregated from stats, daily challenge, game history, and streak data.
class AchievementCheckData {
  final int totalWins;
  final int totalNoMistake;
  final int hardPlusWins;
  final int bestTime;
  final int bestScore;
  final int totalPlayTime;
  final int difficultiesWon;
  final int timeAttackWins;
  final bool bigBoardCleared;
  final int dailyCompleted;
  final int dailyStreak;
  final int streakBest;

  const AchievementCheckData({
    this.totalWins = 0,
    this.totalNoMistake = 0,
    this.hardPlusWins = 0,
    this.bestTime = 0,
    this.bestScore = 0,
    this.totalPlayTime = 0,
    this.difficultiesWon = 0,
    this.timeAttackWins = 0,
    this.bigBoardCleared = false,
    this.dailyCompleted = 0,
    this.dailyStreak = 0,
    this.streakBest = 0,
  });

  Map<String, dynamic> toJson() => {
        'totalWins': totalWins,
        'totalNoMistake': totalNoMistake,
        'hardPlusWins': hardPlusWins,
        'bestTime': bestTime,
        'bestScore': bestScore,
        'totalPlayTime': totalPlayTime,
        'difficultiesWon': difficultiesWon,
        'timeAttackWins': timeAttackWins,
        'bigBoardCleared': bigBoardCleared,
        'dailyCompleted': dailyCompleted,
        'dailyStreak': dailyStreak,
        'streakBest': streakBest,
      };

  factory AchievementCheckData.fromJson(Map<String, dynamic> json) {
    return AchievementCheckData(
      totalWins: json['totalWins'] as int? ?? 0,
      totalNoMistake: json['totalNoMistake'] as int? ?? 0,
      hardPlusWins: json['hardPlusWins'] as int? ?? 0,
      bestTime: json['bestTime'] as int? ?? 0,
      bestScore: json['bestScore'] as int? ?? 0,
      totalPlayTime: json['totalPlayTime'] as int? ?? 0,
      difficultiesWon: json['difficultiesWon'] as int? ?? 0,
      timeAttackWins: json['timeAttackWins'] as int? ?? 0,
      bigBoardCleared: json['bigBoardCleared'] as bool? ?? false,
      dailyCompleted: json['dailyCompleted'] as int? ?? 0,
      dailyStreak: json['dailyStreak'] as int? ?? 0,
      streakBest: json['streakBest'] as int? ?? 0,
    );
  }
}

/// All achievement definitions from the web app.
///
/// These match the ACHIEVEMENTS array in utils/achievements.js.
class AchievementDefinitions {
  static const List<AchievementCategory> categories = [
    AchievementCategory(key: 'beginner', label: '첫걸음'),
    AchievementCategory(key: 'skill', label: '실력'),
    AchievementCategory(key: 'daily', label: '일일도전'),
    AchievementCategory(key: 'challenge', label: '도전'),
  ];

  static const List<AchievementDef> all = [
    // --- 첫걸음 (4) ---
    AchievementDef(id: 'firstWin', category: 'beginner', icon: '\u2B50', title: '첫 승리', desc: '게임 1회 승리'),
    AchievementDef(id: 'firstDaily', category: 'beginner', icon: '\uD83D\uDCC5', title: '첫 일일도전', desc: '일일 도전 1회 완료'),
    AchievementDef(id: 'firstPerfect', category: 'beginner', icon: '\uD83D\uDC8E', title: '완벽한 시작', desc: '실수 없이 1회 승리'),
    AchievementDef(id: 'firstTimeAttack', category: 'beginner', icon: '\u23F0', title: '시간과의 싸움', desc: '타임어택 1회 승리'),

    // --- 실력 (6) ---
    AchievementDef(id: 'win10', category: 'skill', icon: '\uD83C\uDFC5', title: '10승 달성', desc: '총 10회 승리'),
    AchievementDef(id: 'win50', category: 'skill', icon: '\uD83C\uDF96\uFE0F', title: '50승 달성', desc: '총 50회 승리'),
    AchievementDef(id: 'win100', category: 'skill', icon: '\uD83D\uDC51', title: '100승 달성', desc: '총 100회 승리'),
    AchievementDef(id: 'perfect5', category: 'skill', icon: '\uD83D\uDCAF', title: '완벽주의자', desc: '실수 없이 5회 승리'),
    AchievementDef(id: 'perfect20', category: 'skill', icon: '\uD83C\uDF1F', title: '장인의 손길', desc: '실수 없이 20회 승리'),
    AchievementDef(id: 'hardClear', category: 'skill', icon: '\u2694\uFE0F', title: '고수의 길', desc: '어려움 이상 난이도 승리'),

    // --- 일일도전 (5) ---
    AchievementDef(id: 'daily7', category: 'daily', icon: '\uD83D\uDDD3\uFE0F', title: '주간 전사', desc: '일일 도전 7회 완료'),
    AchievementDef(id: 'daily30', category: 'daily', icon: '\uD83D\uDCC6', title: '월간 마스터', desc: '일일 도전 30회 완료'),
    AchievementDef(id: 'streak3', category: 'daily', icon: '\uD83D\uDD25', title: '연승 3일', desc: '일일 도전 3연승'),
    AchievementDef(id: 'streak7', category: 'daily', icon: '\u26A1', title: '연승 7일', desc: '일일 도전 7연승'),
    AchievementDef(id: 'streak30', category: 'daily', icon: '\uD83C\uDF0B', title: '연승 30일', desc: '일일 도전 30연승'),

    // --- 도전 (8) ---
    AchievementDef(id: 'speedRun', category: 'challenge', icon: '\uD83D\uDE80', title: '스피드러너', desc: '5분 이내 클리어'),
    AchievementDef(id: 'scoreKing', category: 'challenge', icon: '\uD83D\uDCB0', title: '점수왕', desc: '단일 게임 10,000점 이상'),
    AchievementDef(id: 'allDifficulty', category: 'challenge', icon: '\uD83C\uDFAF', title: '올라운더', desc: '5개 난이도 모두 승리'),
    AchievementDef(id: 'bigBoard', category: 'challenge', icon: '\uD83D\uDD32', title: '빅 보드', desc: '12\u00D712 이상 보드 클리어'),
    AchievementDef(id: 'marathon', category: 'challenge', icon: '\uD83C\uDFC3', title: '마라톤', desc: '총 플레이 시간 10시간 달성'),
    AchievementDef(id: 'streak_7', category: 'challenge', icon: '\uD83D\uDD25', title: '일주일 연속', desc: '7일 연속 퍼즐 풀기'),
    AchievementDef(id: 'streak_30', category: 'challenge', icon: '\uD83C\uDF1F', title: '한 달 연속', desc: '30일 연속 퍼즐 풀기'),
    AchievementDef(id: 'streak_100', category: 'challenge', icon: '\uD83D\uDC8E', title: '100일 연속', desc: '100일 연속 퍼즐 풀기'),
  ];

  /// Find an achievement definition by id.
  static AchievementDef? findById(String id) {
    for (final def in all) {
      if (def.id == id) return def;
    }
    return null;
  }

  /// Get all definitions for a specific category.
  static List<AchievementDef> byCategory(String category) {
    return all.where((d) => d.category == category).toList();
  }
}
