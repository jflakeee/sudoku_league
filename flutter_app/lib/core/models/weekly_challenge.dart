/// Weekly challenge progress model.
///
/// Tracks whether the current week's challenge has been completed.

/// Weekly challenge progress data.
class WeeklyChallenge {
  /// Whether this week's challenge has been completed.
  final bool completed;

  /// Time taken in seconds.
  final int time;

  /// Number of mistakes made.
  final int mistakes;

  /// ISO week number.
  final int week;

  /// Score achieved.
  final int score;

  const WeeklyChallenge({
    this.completed = false,
    this.time = 0,
    this.mistakes = 0,
    this.week = 0,
    this.score = 0,
  });

  WeeklyChallenge copyWith({
    bool? completed,
    int? time,
    int? mistakes,
    int? week,
    int? score,
  }) {
    return WeeklyChallenge(
      completed: completed ?? this.completed,
      time: time ?? this.time,
      mistakes: mistakes ?? this.mistakes,
      week: week ?? this.week,
      score: score ?? this.score,
    );
  }

  Map<String, dynamic> toJson() => {
        'completed': completed,
        'time': time,
        'mistakes': mistakes,
        'week': week,
        'score': score,
      };

  factory WeeklyChallenge.fromJson(Map<String, dynamic> json) {
    return WeeklyChallenge(
      completed: json['completed'] as bool? ?? false,
      time: json['time'] as int? ?? 0,
      mistakes: json['mistakes'] as int? ?? 0,
      week: json['week'] as int? ?? 0,
      score: json['score'] as int? ?? 0,
    );
  }

  @override
  String toString() =>
      'WeeklyChallenge(week=$week, completed=$completed, score=$score)';
}
