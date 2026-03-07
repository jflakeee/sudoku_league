/// Leaderboard Service (P3-03) — PARTIAL STUB
///
/// Abstract interface for leaderboard management.
/// [LocalLeaderboardService] stores scores in memory only (lost on restart).
/// Requires Phase 3 Firestore integration for persistent cloud leaderboard.

import '../models/leaderboard_entry.dart';

/// Abstract leaderboard service.
abstract class LeaderboardService {
  /// Get top entries for a leaderboard.
  Future<List<LeaderboardEntry>> getTopEntries(
    LeaderboardKey key, {
    int limit = 50,
  });

  /// Get the current user's rank.
  Future<int?> getUserRank(LeaderboardKey key, String uid);

  /// Submit a score to the leaderboard.
  Future<void> submitScore(
    LeaderboardKey key,
    LeaderboardEntry entry,
  );
}

/// Local-only leaderboard using Hive storage.
class LocalLeaderboardService implements LeaderboardService {
  final Map<String, List<LeaderboardEntry>> _boards = {};

  @override
  Future<List<LeaderboardEntry>> getTopEntries(
    LeaderboardKey key, {
    int limit = 50,
  }) async {
    final entries = _boards[key.id] ?? [];
    entries.sort((a, b) => b.score.compareTo(a.score));
    return entries.take(limit).toList();
  }

  @override
  Future<int?> getUserRank(LeaderboardKey key, String uid) async {
    final entries = _boards[key.id] ?? [];
    entries.sort((a, b) => b.score.compareTo(a.score));
    for (int i = 0; i < entries.length; i++) {
      if (entries[i].uid == uid) return i + 1;
    }
    return null;
  }

  @override
  Future<void> submitScore(
    LeaderboardKey key,
    LeaderboardEntry entry,
  ) async {
    _boards.putIfAbsent(key.id, () => []);
    final entries = _boards[key.id]!;

    // Remove existing entry for this user
    entries.removeWhere((e) => e.uid == entry.uid);

    // Add new entry
    entries.add(entry);

    // Keep only top 100
    entries.sort((a, b) => b.score.compareTo(a.score));
    if (entries.length > 100) {
      entries.removeRange(100, entries.length);
    }
  }
}
