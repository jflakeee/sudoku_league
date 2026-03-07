/// Weekly Challenge Seed Service
///
/// Provides deterministic, week-based challenge generation.
/// Each week features a rotating difficulty and variant combination.
/// Ported from `src/js/utils/weekly-seed.js`.

/// Configuration for a weekly challenge.
class WeeklyConfig {
  /// Week number since epoch.
  final int week;

  /// Seed string for puzzle generation.
  final String seed;

  /// Difficulty for this week.
  final String difficulty;

  /// Variant for this week.
  final String variant;

  /// Board size (always 9 for weekly challenges).
  final int boardSize;

  /// ISO date string for the start of the week (Monday).
  final String weekStart;

  /// ISO date string for the end of the week (Sunday).
  final String weekEnd;

  const WeeklyConfig({
    required this.week,
    required this.seed,
    required this.difficulty,
    required this.variant,
    required this.boardSize,
    required this.weekStart,
    required this.weekEnd,
  });

  @override
  String toString() =>
      'WeeklyConfig(week=$week, $difficulty, $variant)';
}

/// Service for weekly challenge seed and configuration generation.
class WeeklySeedService {
  const WeeklySeedService();

  // -------------------------------------------------------------------------
  // Epoch: Monday of week 0
  // -------------------------------------------------------------------------

  /// The epoch date used for week number calculation.
  static final DateTime _epoch = DateTime.utc(2026, 1, 5); // Monday

  // -------------------------------------------------------------------------
  // Rotation tables
  // -------------------------------------------------------------------------

  static const List<String> _difficulties = [
    'easy',
    'normal',
    'hard',
    'expert',
    'hard',
  ];

  static const List<String> _variants = [
    'standard',
    'diagonal',
    'standard',
    'standard',
    'standard',
  ];

  // -------------------------------------------------------------------------
  // Public API
  // -------------------------------------------------------------------------

  /// Get the week number for a given date (weeks since epoch).
  int getWeekNumber(DateTime date) {
    final diff = date.toUtc().difference(_epoch);
    final weeks = diff.inDays ~/ 7;
    return weeks < 0 ? 0 : weeks;
  }

  /// Get a deterministic seed string for the given week.
  String getWeeklySeed(DateTime date) {
    final week = getWeekNumber(date);
    return 'weekly-$week-sudoku-league';
  }

  /// Get the full weekly challenge configuration for a given date.
  WeeklyConfig getWeeklyConfig(DateTime date) {
    final week = getWeekNumber(date);
    final difficulty = _difficulties[week % _difficulties.length];
    final variant = _variants[week % _variants.length];

    // Calculate week start (Monday) and end (Sunday)
    final weekStart = _epoch.add(Duration(days: week * 7));
    final weekEnd = weekStart.add(const Duration(days: 6));

    return WeeklyConfig(
      week: week,
      seed: getWeeklySeed(date),
      difficulty: difficulty,
      variant: variant,
      boardSize: 9,
      weekStart: _formatDate(weekStart),
      weekEnd: _formatDate(weekEnd),
    );
  }

  /// Get the weekly difficulty for a given date.
  String getWeeklyDifficulty(DateTime date) {
    final week = getWeekNumber(date);
    return _difficulties[week % _difficulties.length];
  }

  /// Get the weekly variant for a given date.
  String getWeeklyVariant(DateTime date) {
    final week = getWeekNumber(date);
    return _variants[week % _variants.length];
  }

  /// Derive a numeric seed from the weekly seed string.
  ///
  /// Uses DJB2 hash, same approach as daily-seed.
  int getWeeklyNumericSeed(DateTime date) {
    final str = getWeeklySeed(date);
    return _hashString(str);
  }

  // -------------------------------------------------------------------------
  // Internal helpers
  // -------------------------------------------------------------------------

  /// Format a Date as "YYYY-MM-DD".
  String _formatDate(DateTime d) {
    final year = d.year.toString();
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// DJB2 string hash -> unsigned 32-bit integer.
  int _hashString(String str) {
    int hash = 5381;
    for (int i = 0; i < str.length; i++) {
      hash = ((hash << 5) + hash + str.codeUnitAt(i)) & 0xFFFFFFFF;
    }
    return hash & 0x7FFFFFFF; // ensure non-negative
  }
}
