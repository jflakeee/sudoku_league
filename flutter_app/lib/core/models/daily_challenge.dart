/// Daily challenge progress model.
///
/// Tracks which daily challenges have been completed and the current streak.

/// Daily challenge progress data.
class DailyChallenge {
  /// List of ISO date strings of completed daily challenges.
  final List<String> completed;

  /// Current daily challenge streak count.
  final int streak;

  const DailyChallenge({
    this.completed = const [],
    this.streak = 0,
  });

  /// Whether a specific date has been completed.
  bool isDateCompleted(String isoDate) => completed.contains(isoDate);

  /// Total number of daily challenges completed.
  int get totalCompleted => completed.length;

  DailyChallenge copyWith({
    List<String>? completed,
    int? streak,
  }) {
    return DailyChallenge(
      completed: completed ?? this.completed,
      streak: streak ?? this.streak,
    );
  }

  /// Mark a date as completed and update streak.
  DailyChallenge markCompleted(String isoDate, {required int newStreak}) {
    if (completed.contains(isoDate)) return this;
    return DailyChallenge(
      completed: [...completed, isoDate],
      streak: newStreak,
    );
  }

  Map<String, dynamic> toJson() => {
        'completed': completed,
        'streak': streak,
      };

  factory DailyChallenge.fromJson(Map<String, dynamic> json) {
    return DailyChallenge(
      completed: (json['completed'] as List<dynamic>?)?.cast<String>() ??
          const [],
      streak: json['streak'] as int? ?? 0,
    );
  }

  @override
  String toString() =>
      'DailyChallenge(completed=${completed.length}, streak=$streak)';
}
