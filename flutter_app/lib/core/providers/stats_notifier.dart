/// Stats Notifier
///
/// Manages per-difficulty game statistics with Hive-backed persistence.
/// Supports classic and time-attack mode stats separately.
/// Mirrors the web app's stats update logic from game-screen.js.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/stats.dart';
import 'storage_provider.dart';

// ---------------------------------------------------------------------------
// Stats State — holds both classic and time-attack stats
// ---------------------------------------------------------------------------

/// Combined stats state for both game modes.
class StatsState {
  /// Classic mode stats (per difficulty).
  final Stats classic;

  /// Time-attack mode stats (per difficulty).
  final Stats timeAttack;

  const StatsState({
    this.classic = const Stats(),
    this.timeAttack = const Stats(),
  });

  StatsState copyWith({Stats? classic, Stats? timeAttack}) {
    return StatsState(
      classic: classic ?? this.classic,
      timeAttack: timeAttack ?? this.timeAttack,
    );
  }

  /// Get the stats for a specific mode.
  Stats forMode(String mode) {
    return mode == 'timeAttack' ? timeAttack : classic;
  }

  @override
  String toString() => 'StatsState(classic=$classic, timeAttack=$timeAttack)';
}

// ---------------------------------------------------------------------------
// Stats Notifier
// ---------------------------------------------------------------------------

/// StateNotifier managing game statistics.
///
/// Loads stats from [StorageService] on creation, and persists every update.
class StatsNotifier extends StateNotifier<StatsState> {
  final StorageService _storage;

  StatsNotifier(this._storage) : super(const StatsState()) {
    _load();
  }

  // -------------------------------------------------------------------------
  // Load / persist
  // -------------------------------------------------------------------------

  void _load() {
    final classic = _storage.loadStats();
    final timeAttack = _storage.loadTimeAttackStats();
    state = StatsState(classic: classic, timeAttack: timeAttack);
  }

  Future<void> _persist() async {
    await _storage.saveStats(state.classic);
    await _storage.saveTimeAttackStats(state.timeAttack);
  }

  // -------------------------------------------------------------------------
  // Record a game start
  // -------------------------------------------------------------------------

  /// Record that a new game was started.
  Future<void> recordGameStarted({
    required String difficulty,
    required String mode,
  }) async {
    final stats = state.forMode(mode);
    final ds = stats[difficulty];
    final updated = stats.withDifficulty(
      difficulty,
      ds.copyWith(gamesStarted: ds.gamesStarted + 1),
    );
    _updateMode(mode, updated);
    await _persist();
  }

  // -------------------------------------------------------------------------
  // Record a game win
  // -------------------------------------------------------------------------

  /// Record a game completion (win).
  ///
  /// Updates: gamesWon, noMistakeWins, bestTime, totalTime, highScores,
  /// currentStreak, bestStreak.
  Future<void> recordGameWon({
    required String difficulty,
    required String mode,
    required int score,
    required int time,
    required int mistakes,
  }) async {
    final stats = state.forMode(mode);
    final ds = stats[difficulty];

    final newGamesWon = ds.gamesWon + 1;
    final newNoMistake = mistakes == 0 ? ds.noMistakeWins + 1 : ds.noMistakeWins;
    final newBestTime =
        (ds.bestTime == 0 || time < ds.bestTime) ? time : ds.bestTime;
    final newTotalTime = ds.totalTime + time;
    final newStreak = ds.currentStreak + 1;
    final newBestStreak =
        newStreak > ds.bestStreak ? newStreak : ds.bestStreak;

    // Update high scores
    final now = DateTime.now().toIso8601String().split('T').first;
    final hs = _updateHighScores(ds.highScores, score, now);

    final updated = stats.withDifficulty(
      difficulty,
      ds.copyWith(
        gamesWon: newGamesWon,
        noMistakeWins: newNoMistake,
        bestTime: newBestTime,
        totalTime: newTotalTime,
        currentStreak: newStreak,
        bestStreak: newBestStreak,
        highScores: hs,
      ),
    );

    _updateMode(mode, updated);
    await _persist();
  }

  // -------------------------------------------------------------------------
  // Record a game loss
  // -------------------------------------------------------------------------

  /// Record a game loss (max mistakes reached without completion).
  Future<void> recordGameLost({
    required String difficulty,
    required String mode,
    required int time,
  }) async {
    final stats = state.forMode(mode);
    final ds = stats[difficulty];

    final updated = stats.withDifficulty(
      difficulty,
      ds.copyWith(
        totalTime: ds.totalTime + time,
        currentStreak: 0,
      ),
    );

    _updateMode(mode, updated);
    await _persist();
  }

  // -------------------------------------------------------------------------
  // Reset
  // -------------------------------------------------------------------------

  /// Reset all statistics.
  Future<void> resetAll() async {
    state = StatsState(
      classic: Stats.defaults(),
      timeAttack: Stats.defaults(),
    );
    await _persist();
  }

  /// Reset stats for a specific mode.
  Future<void> resetMode(String mode) async {
    _updateMode(mode, Stats.defaults());
    await _persist();
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  void _updateMode(String mode, Stats updated) {
    if (mode == 'timeAttack') {
      state = state.copyWith(timeAttack: updated);
    } else {
      state = state.copyWith(classic: updated);
    }
  }

  /// Update high scores with a new score value.
  ///
  /// Resets period-specific scores when the period changes.
  HighScores _updateHighScores(
    HighScores current,
    int score,
    String todayDate,
  ) {
    final lastDate = current.lastDate;

    int today = current.today;
    int thisWeek = current.thisWeek;
    int thisMonth = current.thisMonth;
    int allTime = current.allTime;

    // Reset period scores if we've entered a new period
    if (lastDate.isNotEmpty && lastDate != todayDate) {
      final last = DateTime.tryParse(lastDate);
      final now = DateTime.tryParse(todayDate);
      if (last != null && now != null) {
        // Different day — reset today
        today = 0;

        // Different ISO week — reset week
        if (_isoWeekNumber(last) != _isoWeekNumber(now) ||
            last.year != now.year) {
          thisWeek = 0;
        }

        // Different month — reset month
        if (last.month != now.month || last.year != now.year) {
          thisMonth = 0;
        }
      }
    }

    // Update each tier if the new score beats the current best
    if (score > today) today = score;
    if (score > thisWeek) thisWeek = score;
    if (score > thisMonth) thisMonth = score;
    if (score > allTime) allTime = score;

    return HighScores(
      today: today,
      thisWeek: thisWeek,
      thisMonth: thisMonth,
      allTime: allTime,
      lastDate: todayDate,
    );
  }

  /// Compute ISO 8601 week number.
  static int _isoWeekNumber(DateTime date) {
    final jan4 = DateTime(date.year, 1, 4);
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    return ((dayOfYear - date.weekday + jan4.weekday + 6) ~/ 7);
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

/// Provider for game statistics.
///
/// Usage:
/// ```dart
/// final classic = ref.watch(statsProvider).classic;
/// final easy = classic['easy'];
/// ref.read(statsProvider.notifier).recordGameWon(...);
/// ```
final statsProvider =
    StateNotifierProvider<StatsNotifier, StatsState>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return StatsNotifier(storage);
});
