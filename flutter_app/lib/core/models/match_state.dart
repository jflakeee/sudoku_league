/// Match State model (P4-01)
///
/// Real-time 1v1 match state for competitive play.

enum MatchPhase {
  /// Waiting for opponent.
  waiting,

  /// Countdown before match starts.
  countdown,

  /// Match in progress.
  playing,

  /// Match completed.
  finished,

  /// Match cancelled or disconnected.
  cancelled,
}

class PlayerProgress {
  final String uid;
  final String displayName;
  final int completedCells;
  final int totalCells;
  final int mistakes;
  final int score;
  final bool finished;
  final int? finishTime;
  final int eloRating;

  const PlayerProgress({
    required this.uid,
    required this.displayName,
    this.completedCells = 0,
    required this.totalCells,
    this.mistakes = 0,
    this.score = 0,
    this.finished = false,
    this.finishTime,
    this.eloRating = 1000,
  });

  double get progress =>
      totalCells == 0 ? 0 : completedCells / totalCells;

  PlayerProgress copyWith({
    int? completedCells,
    int? mistakes,
    int? score,
    bool? finished,
    int? finishTime,
  }) {
    return PlayerProgress(
      uid: uid,
      displayName: displayName,
      completedCells: completedCells ?? this.completedCells,
      totalCells: totalCells,
      mistakes: mistakes ?? this.mistakes,
      score: score ?? this.score,
      finished: finished ?? this.finished,
      finishTime: finishTime ?? this.finishTime,
      eloRating: eloRating,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'displayName': displayName,
        'completedCells': completedCells,
        'totalCells': totalCells,
        'mistakes': mistakes,
        'score': score,
        'finished': finished,
        'finishTime': finishTime,
        'eloRating': eloRating,
      };

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    return PlayerProgress(
      uid: json['uid'] as String,
      displayName: json['displayName'] as String,
      completedCells: json['completedCells'] as int? ?? 0,
      totalCells: json['totalCells'] as int,
      mistakes: json['mistakes'] as int? ?? 0,
      score: json['score'] as int? ?? 0,
      finished: json['finished'] as bool? ?? false,
      finishTime: json['finishTime'] as int?,
      eloRating: json['eloRating'] as int? ?? 1000,
    );
  }
}

class MatchState {
  final String matchId;
  final MatchPhase phase;
  final String difficulty;
  final String variant;
  final int boardSize;
  final String puzzleSeed;
  final PlayerProgress player1;
  final PlayerProgress player2;
  final String? winnerId;
  final DateTime createdAt;
  final int? countdownSeconds;

  const MatchState({
    required this.matchId,
    this.phase = MatchPhase.waiting,
    required this.difficulty,
    this.variant = 'standard',
    this.boardSize = 9,
    required this.puzzleSeed,
    required this.player1,
    required this.player2,
    this.winnerId,
    required this.createdAt,
    this.countdownSeconds,
  });

  MatchState copyWith({
    MatchPhase? phase,
    PlayerProgress? player1,
    PlayerProgress? player2,
    String? winnerId,
    int? countdownSeconds,
  }) {
    return MatchState(
      matchId: matchId,
      phase: phase ?? this.phase,
      difficulty: difficulty,
      variant: variant,
      boardSize: boardSize,
      puzzleSeed: puzzleSeed,
      player1: player1 ?? this.player1,
      player2: player2 ?? this.player2,
      winnerId: winnerId ?? this.winnerId,
      createdAt: createdAt,
      countdownSeconds: countdownSeconds ?? this.countdownSeconds,
    );
  }

  Map<String, dynamic> toJson() => {
        'matchId': matchId,
        'phase': phase.name,
        'difficulty': difficulty,
        'variant': variant,
        'boardSize': boardSize,
        'puzzleSeed': puzzleSeed,
        'player1': player1.toJson(),
        'player2': player2.toJson(),
        'winnerId': winnerId,
        'createdAt': createdAt.toIso8601String(),
        'countdownSeconds': countdownSeconds,
      };

  factory MatchState.fromJson(Map<String, dynamic> json) {
    return MatchState(
      matchId: json['matchId'] as String,
      phase: MatchPhase.values.firstWhere(
        (p) => p.name == json['phase'],
        orElse: () => MatchPhase.waiting,
      ),
      difficulty: json['difficulty'] as String,
      variant: json['variant'] as String? ?? 'standard',
      boardSize: json['boardSize'] as int? ?? 9,
      puzzleSeed: json['puzzleSeed'] as String,
      player1: PlayerProgress.fromJson(
          json['player1'] as Map<String, dynamic>),
      player2: PlayerProgress.fromJson(
          json['player2'] as Map<String, dynamic>),
      winnerId: json['winnerId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      countdownSeconds: json['countdownSeconds'] as int?,
    );
  }
}

/// ELO rating calculation.
class EloCalculator {
  static const int kFactor = 32;

  /// Calculate new ratings after a match.
  ///
  /// Returns (newRating1, newRating2).
  static (int, int) calculate(int rating1, int rating2, double score1) {
    final expected1 = 1.0 / (1.0 + _pow10((rating2 - rating1) / 400.0));
    final expected2 = 1.0 - expected1;
    final score2 = 1.0 - score1;

    final newRating1 = (rating1 + kFactor * (score1 - expected1)).round();
    final newRating2 = (rating2 + kFactor * (score2 - expected2)).round();

    return (newRating1.clamp(100, 3000), newRating2.clamp(100, 3000));
  }

  static double _pow10(double x) {
    double result = 1.0;
    for (int i = 0; i < x.abs().floor(); i++) {
      result *= 10;
    }
    final frac = x.abs() - x.abs().floor();
    result *= (1.0 + frac * 2.302585); // ln(10) approximation
    return x >= 0 ? result : 1.0 / result;
  }
}
