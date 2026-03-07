/// Daily Challenge Seed Service
///
/// Provides deterministic, date-based seed generation so that every
/// player sees the same daily puzzle for a given date.
/// Ported from `src/js/utils/daily-seed.js`.

/// Service for daily challenge seed and configuration generation.
class DailySeedService {
  const DailySeedService();

  // -------------------------------------------------------------------------
  // Difficulty cycle
  // -------------------------------------------------------------------------

  /// Difficulty rotation: cycles through all 5 difficulties by day of month.
  static const List<String> _difficultyCycle = [
    'easy',
    'normal',
    'hard',
    'expert',
    'master',
  ];

  /// Variant rotation by day of week.
  ///
  /// Sunday & Monday: standard
  /// Tuesday: diagonal
  /// Wednesday: anti-knight
  /// Thursday: anti-king
  /// Friday: windoku
  /// Saturday: even-odd
  static const List<String> _variantCycle = [
    'standard', // Sunday (0)
    'standard', // Monday (1)
    'diagonal', // Tuesday (2)
    'anti-knight', // Wednesday (3)
    'anti-king', // Thursday (4)
    'windoku', // Friday (5)
    'even-odd', // Saturday (6)
  ];

  // -------------------------------------------------------------------------
  // Public API
  // -------------------------------------------------------------------------

  /// Derive a numeric seed from a date.
  ///
  /// Uses DJB2 hash on the ISO date string "YYYY-MM-DD".
  /// Returns a non-negative 32-bit integer.
  int getDailySeed(DateTime date) {
    final dateString = _formatDateString(date);
    return _hashString(dateString);
  }

  /// Return the daily-challenge difficulty for a given date.
  ///
  /// Cycles through 'easy', 'normal', 'hard', 'expert', 'master'
  /// based on the day of the month (1-indexed).
  String getDailyDifficulty(DateTime date) {
    final dayOfMonth = date.day; // 1-31
    return _difficultyCycle[(dayOfMonth - 1) % _difficultyCycle.length];
  }

  /// Return the daily-challenge variant for a given date.
  ///
  /// Based on day of week (see [_variantCycle]).
  String getDailyVariant(DateTime date) {
    final dayOfWeek = date.weekday % 7; // DateTime.weekday: Mon=1..Sun=7 -> 0=Sun
    return _variantCycle[dayOfWeek];
  }

  /// Return a short badge label for a daily variant.
  String getVariantBadge(String variant) {
    const badges = {
      'standard': '',
      'diagonal': 'D',
      'anti-knight': 'N',
      'anti-king': 'K',
      'windoku': 'W',
      'even-odd': 'E',
    };
    return badges[variant] ?? '';
  }

  /// Create a deterministic pseudo-random number generator.
  ///
  /// Uses the Mulberry32 PRNG algorithm which yields a full 2^32 period.
  /// Returns a function that produces floats in [0, 1) on each call.
  double Function() seededRandom(int seed) {
    int s = seed;
    return () {
      s = (s + 0x6d2b79f5) & 0xFFFFFFFF;
      int t = _imul(s ^ (s >>> 15), 1 | s);
      t = (t + _imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) & 0x7FFFFFFF) / 2147483648.0;
    };
  }

  /// Format a date string for today's challenge key.
  String getDateKey(DateTime date) => _formatDateString(date);

  // -------------------------------------------------------------------------
  // Internal helpers
  // -------------------------------------------------------------------------

  /// Format a Date as "YYYY-MM-DD".
  String _formatDateString(DateTime d) {
    final year = d.year.toString();
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// DJB2 string hash -> unsigned 32-bit integer.
  int _hashString(String str) {
    int hash = 5381;
    for (int i = 0; i < str.length; i++) {
      // hash * 33 + charCode, wrapping to 32-bit
      hash = ((hash << 5) + hash + str.codeUnitAt(i)) & 0xFFFFFFFF;
    }
    return hash & 0x7FFFFFFF; // ensure non-negative
  }

  /// Emulate JavaScript's Math.imul (32-bit integer multiplication).
  static int _imul(int a, int b) {
    final aLo = a & 0xFFFF;
    final bLo = b & 0xFFFF;
    return ((aLo * b + ((a >>> 16) * bLo << 16)) & 0xFFFFFFFF);
  }
}
