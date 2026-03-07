/// Statistics models.
///
/// Mirrors the web app's per-difficulty stats structure.
/// Stats are keyed by mode + boardSize + variant.

/// High score records for different time periods.
class HighScores {
  final int today;
  final int thisWeek;
  final int thisMonth;
  final int allTime;

  /// ISO date string of the last update (for period reset detection).
  final String lastDate;

  const HighScores({
    this.today = 0,
    this.thisWeek = 0,
    this.thisMonth = 0,
    this.allTime = 0,
    this.lastDate = '',
  });

  HighScores copyWith({
    int? today,
    int? thisWeek,
    int? thisMonth,
    int? allTime,
    String? lastDate,
  }) {
    return HighScores(
      today: today ?? this.today,
      thisWeek: thisWeek ?? this.thisWeek,
      thisMonth: thisMonth ?? this.thisMonth,
      allTime: allTime ?? this.allTime,
      lastDate: lastDate ?? this.lastDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'today': today,
        'thisWeek': thisWeek,
        'thisMonth': thisMonth,
        'allTime': allTime,
        'lastDate': lastDate,
      };

  factory HighScores.fromJson(Map<String, dynamic> json) {
    return HighScores(
      today: json['today'] as int? ?? 0,
      thisWeek: json['thisWeek'] as int? ?? 0,
      thisMonth: json['thisMonth'] as int? ?? 0,
      allTime: json['allTime'] as int? ?? 0,
      lastDate: json['lastDate'] as String? ?? '',
    );
  }
}

/// Statistics for a single difficulty level.
class DifficultyStats {
  final int gamesStarted;
  final int gamesWon;
  final int noMistakeWins;
  final int bestTime;
  final int totalTime;
  final int currentStreak;
  final int bestStreak;
  final HighScores highScores;

  const DifficultyStats({
    this.gamesStarted = 0,
    this.gamesWon = 0,
    this.noMistakeWins = 0,
    this.bestTime = 0,
    this.totalTime = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.highScores = const HighScores(),
  });

  DifficultyStats copyWith({
    int? gamesStarted,
    int? gamesWon,
    int? noMistakeWins,
    int? bestTime,
    int? totalTime,
    int? currentStreak,
    int? bestStreak,
    HighScores? highScores,
  }) {
    return DifficultyStats(
      gamesStarted: gamesStarted ?? this.gamesStarted,
      gamesWon: gamesWon ?? this.gamesWon,
      noMistakeWins: noMistakeWins ?? this.noMistakeWins,
      bestTime: bestTime ?? this.bestTime,
      totalTime: totalTime ?? this.totalTime,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      highScores: highScores ?? this.highScores,
    );
  }

  Map<String, dynamic> toJson() => {
        'gamesStarted': gamesStarted,
        'gamesWon': gamesWon,
        'noMistakeWins': noMistakeWins,
        'bestTime': bestTime,
        'totalTime': totalTime,
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
        'highScores': highScores.toJson(),
      };

  factory DifficultyStats.fromJson(Map<String, dynamic> json) {
    return DifficultyStats(
      gamesStarted: json['gamesStarted'] as int? ?? 0,
      gamesWon: json['gamesWon'] as int? ?? 0,
      noMistakeWins: json['noMistakeWins'] as int? ?? 0,
      bestTime: json['bestTime'] as int? ?? 0,
      totalTime: json['totalTime'] as int? ?? 0,
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      highScores: json['highScores'] != null
          ? HighScores.fromJson(json['highScores'] as Map<String, dynamic>)
          : const HighScores(),
    );
  }
}

/// All statistics, keyed by difficulty.
///
/// Difficulties: 'easy', 'normal', 'hard', 'expert', 'master'.
class Stats {
  /// Per-difficulty stats map.
  final Map<String, DifficultyStats> byDifficulty;

  static const List<String> difficulties = [
    'easy',
    'normal',
    'hard',
    'expert',
    'master',
  ];

  const Stats({this.byDifficulty = const {}});

  /// Create default stats with empty entries for all difficulties.
  factory Stats.defaults() {
    return Stats(
      byDifficulty: {
        for (final d in difficulties) d: const DifficultyStats(),
      },
    );
  }

  /// Get stats for a specific difficulty (returns defaults if missing).
  DifficultyStats operator [](String difficulty) {
    return byDifficulty[difficulty] ?? const DifficultyStats();
  }

  Stats copyWith({Map<String, DifficultyStats>? byDifficulty}) {
    return Stats(byDifficulty: byDifficulty ?? this.byDifficulty);
  }

  /// Update stats for a specific difficulty.
  Stats withDifficulty(String difficulty, DifficultyStats stats) {
    return Stats(
      byDifficulty: {
        ...byDifficulty,
        difficulty: stats,
      },
    );
  }

  /// Total wins across all difficulties.
  int get totalWins =>
      byDifficulty.values.fold(0, (sum, s) => sum + s.gamesWon);

  /// Total games started across all difficulties.
  int get totalGamesStarted =>
      byDifficulty.values.fold(0, (sum, s) => sum + s.gamesStarted);

  /// Total play time across all difficulties (seconds).
  int get totalPlayTime =>
      byDifficulty.values.fold(0, (sum, s) => sum + s.totalTime);

  /// Best time across all difficulties (0 if no wins).
  int get bestTime {
    int best = 0;
    for (final s in byDifficulty.values) {
      if (s.bestTime > 0 && (best == 0 || s.bestTime < best)) {
        best = s.bestTime;
      }
    }
    return best;
  }

  Map<String, dynamic> toJson() => {
        for (final entry in byDifficulty.entries)
          entry.key: entry.value.toJson(),
      };

  factory Stats.fromJson(Map<String, dynamic> json) {
    final map = <String, DifficultyStats>{};
    for (final d in difficulties) {
      if (json[d] != null && json[d] is Map<String, dynamic>) {
        map[d] = DifficultyStats.fromJson(json[d] as Map<String, dynamic>);
      } else {
        map[d] = const DifficultyStats();
      }
    }
    return Stats(byDifficulty: map);
  }

  @override
  String toString() =>
      'Stats(totalWins=$totalWins, totalTime=$totalPlayTime)';
}
