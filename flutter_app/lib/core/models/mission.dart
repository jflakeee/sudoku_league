/// Mission system models.
///
/// Daily and weekly missions with progress tracking, XP rewards,
/// and deterministic seed-based generation.

/// Types of missions available in the system.
enum MissionType {
  winGames,
  winWithoutMistakes,
  winDifficulty,
  winVariant,
  completeFast,
  useNoHints,
  streak,
  dailyChallenge,
  scoreAbove,
  winBoardSize,
}

/// A single mission with progress tracking.
class Mission {
  /// Unique identifier (e.g., 'daily_20260306_0').
  final String id;

  /// The type of mission.
  final MissionType type;

  /// Korean title.
  final String titleKo;

  /// English title.
  final String titleEn;

  /// Korean description.
  final String descriptionKo;

  /// English description.
  final String descriptionEn;

  /// Target count to complete the mission (e.g., win 3 games).
  final int target;

  /// Current progress toward the target.
  final int current;

  /// XP reward for completing the mission.
  final int xpReward;

  /// Whether the mission has been completed.
  final bool completed;

  /// Whether the reward has been claimed.
  final bool claimed;

  /// Additional parameters (difficulty, variant, boardSize, timeLimit, etc.).
  final Map<String, dynamic>? params;

  const Mission({
    required this.id,
    required this.type,
    required this.titleKo,
    required this.titleEn,
    required this.descriptionKo,
    required this.descriptionEn,
    required this.target,
    this.current = 0,
    required this.xpReward,
    this.completed = false,
    this.claimed = false,
    this.params,
  });

  /// Whether the mission target has been met.
  bool get isComplete => current >= target;

  /// Progress ratio (0.0 to 1.0).
  double get progress => target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;

  Mission copyWith({
    String? id,
    MissionType? type,
    String? titleKo,
    String? titleEn,
    String? descriptionKo,
    String? descriptionEn,
    int? target,
    int? current,
    int? xpReward,
    bool? completed,
    bool? claimed,
    Map<String, dynamic>? params,
    bool clearParams = false,
  }) {
    return Mission(
      id: id ?? this.id,
      type: type ?? this.type,
      titleKo: titleKo ?? this.titleKo,
      titleEn: titleEn ?? this.titleEn,
      descriptionKo: descriptionKo ?? this.descriptionKo,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      target: target ?? this.target,
      current: current ?? this.current,
      xpReward: xpReward ?? this.xpReward,
      completed: completed ?? this.completed,
      claimed: claimed ?? this.claimed,
      params: clearParams ? null : (params ?? this.params),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'titleKo': titleKo,
        'titleEn': titleEn,
        'descriptionKo': descriptionKo,
        'descriptionEn': descriptionEn,
        'target': target,
        'current': current,
        'xpReward': xpReward,
        'completed': completed,
        'claimed': claimed,
        if (params != null) 'params': params,
      };

  factory Mission.fromJson(Map<String, dynamic> json) {
    return Mission(
      id: json['id'] as String? ?? '',
      type: MissionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => MissionType.winGames,
      ),
      titleKo: json['titleKo'] as String? ?? '',
      titleEn: json['titleEn'] as String? ?? '',
      descriptionKo: json['descriptionKo'] as String? ?? '',
      descriptionEn: json['descriptionEn'] as String? ?? '',
      target: json['target'] as int? ?? 1,
      current: json['current'] as int? ?? 0,
      xpReward: json['xpReward'] as int? ?? 0,
      completed: json['completed'] as bool? ?? false,
      claimed: json['claimed'] as bool? ?? false,
      params: json['params'] != null
          ? Map<String, dynamic>.from(json['params'] as Map)
          : null,
    );
  }

  @override
  String toString() =>
      'Mission($id, $type, $current/$target, completed=$completed, claimed=$claimed)';
}

/// A set of daily and weekly missions with date tracking.
class MissionSet {
  /// Daily missions (typically 3).
  final List<Mission> daily;

  /// Weekly missions (typically 3).
  final List<Mission> weekly;

  /// The date these daily missions were generated for (YYYY-MM-DD).
  final String dailyDate;

  /// The Monday of the week these weekly missions were generated for (YYYY-MM-DD).
  final String weeklyStartDate;

  const MissionSet({
    this.daily = const [],
    this.weekly = const [],
    this.dailyDate = '',
    this.weeklyStartDate = '',
  });

  /// Number of completed daily missions.
  int get dailyCompleted => daily.where((m) => m.completed).length;

  /// Number of completed weekly missions.
  int get weeklyCompleted => weekly.where((m) => m.completed).length;

  /// Whether all daily missions are completed.
  bool get allDailyComplete => daily.isNotEmpty && daily.every((m) => m.completed);

  /// Whether all weekly missions are completed.
  bool get allWeeklyComplete => weekly.isNotEmpty && weekly.every((m) => m.completed);

  /// Whether all daily rewards have been claimed.
  bool get allDailyClaimed => daily.isNotEmpty && daily.every((m) => m.claimed);

  /// Whether all weekly rewards have been claimed.
  bool get allWeeklyClaimed => weekly.isNotEmpty && weekly.every((m) => m.claimed);

  /// Number of unclaimed completed daily missions.
  int get dailyUnclaimedCount =>
      daily.where((m) => m.completed && !m.claimed).length;

  /// Number of unclaimed completed weekly missions.
  int get weeklyUnclaimedCount =>
      weekly.where((m) => m.completed && !m.claimed).length;

  MissionSet copyWith({
    List<Mission>? daily,
    List<Mission>? weekly,
    String? dailyDate,
    String? weeklyStartDate,
  }) {
    return MissionSet(
      daily: daily ?? this.daily,
      weekly: weekly ?? this.weekly,
      dailyDate: dailyDate ?? this.dailyDate,
      weeklyStartDate: weeklyStartDate ?? this.weeklyStartDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'daily': daily.map((m) => m.toJson()).toList(),
        'weekly': weekly.map((m) => m.toJson()).toList(),
        'dailyDate': dailyDate,
        'weeklyStartDate': weeklyStartDate,
      };

  factory MissionSet.fromJson(Map<String, dynamic> json) {
    return MissionSet(
      daily: (json['daily'] as List<dynamic>?)
              ?.map((e) => Mission.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      weekly: (json['weekly'] as List<dynamic>?)
              ?.map((e) => Mission.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      dailyDate: json['dailyDate'] as String? ?? '',
      weeklyStartDate: json['weeklyStartDate'] as String? ?? '',
    );
  }

  @override
  String toString() =>
      'MissionSet(daily=${daily.length}, weekly=${weekly.length}, '
      'dailyDate=$dailyDate, weeklyStartDate=$weeklyStartDate)';
}
