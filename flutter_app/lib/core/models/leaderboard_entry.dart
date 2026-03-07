/// Leaderboard Entry model (P3-03)
///
/// Represents a single entry in a leaderboard.

class LeaderboardEntry {
  final String uid;
  final String displayName;
  final String? photoURL;
  final int score;
  final int time;
  final int rank;
  final DateTime updatedAt;

  const LeaderboardEntry({
    required this.uid,
    required this.displayName,
    this.photoURL,
    required this.score,
    required this.time,
    required this.rank,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'displayName': displayName,
        'photoURL': photoURL,
        'score': score,
        'time': time,
        'rank': rank,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      uid: json['uid'] as String,
      displayName: json['displayName'] as String,
      photoURL: json['photoURL'] as String?,
      score: json['score'] as int,
      time: json['time'] as int,
      rank: json['rank'] as int? ?? 0,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}

/// Leaderboard filter/query key.
class LeaderboardKey {
  final String difficulty;
  final String variant;
  final String period; // 'daily', 'weekly', 'allTime'

  const LeaderboardKey({
    required this.difficulty,
    this.variant = 'standard',
    this.period = 'allTime',
  });

  String get id => '${difficulty}_${variant}_$period';
}
