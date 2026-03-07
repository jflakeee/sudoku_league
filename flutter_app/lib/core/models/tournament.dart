/// Tournament model (P4-07)
///
/// Bracket-based tournament system with elimination rounds.

enum TournamentPhase {
  registration,
  inProgress,
  finished,
  cancelled,
}

enum TournamentFormat {
  singleElimination,
  doubleElimination,
  roundRobin,
  swiss,
}

class TournamentMatch {
  final String matchId;
  final int round;
  final int position;
  final String? player1Id;
  final String? player2Id;
  final String? winnerId;
  final int? player1Score;
  final int? player2Score;
  final bool completed;

  const TournamentMatch({
    required this.matchId,
    required this.round,
    required this.position,
    this.player1Id,
    this.player2Id,
    this.winnerId,
    this.player1Score,
    this.player2Score,
    this.completed = false,
  });

  Map<String, dynamic> toJson() => {
        'matchId': matchId,
        'round': round,
        'position': position,
        'player1Id': player1Id,
        'player2Id': player2Id,
        'winnerId': winnerId,
        'player1Score': player1Score,
        'player2Score': player2Score,
        'completed': completed,
      };

  factory TournamentMatch.fromJson(Map<String, dynamic> json) {
    return TournamentMatch(
      matchId: json['matchId'] as String,
      round: json['round'] as int,
      position: json['position'] as int,
      player1Id: json['player1Id'] as String?,
      player2Id: json['player2Id'] as String?,
      winnerId: json['winnerId'] as String?,
      player1Score: json['player1Score'] as int?,
      player2Score: json['player2Score'] as int?,
      completed: json['completed'] as bool? ?? false,
    );
  }
}

class Tournament {
  final String id;
  final String name;
  final TournamentPhase phase;
  final TournamentFormat format;
  final String difficulty;
  final String variant;
  final int maxPlayers;
  final List<String> playerIds;
  final List<TournamentMatch> matches;
  final int currentRound;
  final int totalRounds;
  final DateTime startTime;
  final DateTime? endTime;
  final int entryFee;
  final Map<int, int> prizeXP; // rank -> XP reward

  const Tournament({
    required this.id,
    required this.name,
    this.phase = TournamentPhase.registration,
    this.format = TournamentFormat.singleElimination,
    this.difficulty = 'normal',
    this.variant = 'standard',
    this.maxPlayers = 8,
    this.playerIds = const [],
    this.matches = const [],
    this.currentRound = 0,
    this.totalRounds = 3,
    required this.startTime,
    this.endTime,
    this.entryFee = 0,
    this.prizeXP = const {1: 500, 2: 300, 3: 150},
  });

  bool get isFull => playerIds.length >= maxPlayers;
  int get playerCount => playerIds.length;

  List<TournamentMatch> get currentRoundMatches =>
      matches.where((m) => m.round == currentRound).toList();

  bool get isCurrentRoundComplete =>
      currentRoundMatches.every((m) => m.completed);

  /// Generate bracket matches for single elimination.
  static List<TournamentMatch> generateBracket(
    List<String> playerIds,
    int totalRounds,
  ) {
    final matches = <TournamentMatch>[];
    int matchIndex = 0;

    // Round 1: pair up players
    final round1Count = playerIds.length ~/ 2;
    for (int i = 0; i < round1Count; i++) {
      matches.add(TournamentMatch(
        matchId: 'match_$matchIndex',
        round: 0,
        position: i,
        player1Id: playerIds[i * 2],
        player2Id: i * 2 + 1 < playerIds.length ? playerIds[i * 2 + 1] : null,
      ));
      matchIndex++;
    }

    // Subsequent rounds: empty slots
    int prevCount = round1Count;
    for (int round = 1; round < totalRounds; round++) {
      final roundCount = prevCount ~/ 2;
      for (int i = 0; i < roundCount; i++) {
        matches.add(TournamentMatch(
          matchId: 'match_$matchIndex',
          round: round,
          position: i,
        ));
        matchIndex++;
      }
      prevCount = roundCount;
    }

    return matches;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phase': phase.name,
        'format': format.name,
        'difficulty': difficulty,
        'variant': variant,
        'maxPlayers': maxPlayers,
        'playerIds': playerIds,
        'matches': matches.map((m) => m.toJson()).toList(),
        'currentRound': currentRound,
        'totalRounds': totalRounds,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
        'entryFee': entryFee,
        'prizeXP': prizeXP.map((k, v) => MapEntry(k.toString(), v)),
      };

  factory Tournament.fromJson(Map<String, dynamic> json) {
    return Tournament(
      id: json['id'] as String,
      name: json['name'] as String,
      phase: TournamentPhase.values.firstWhere(
        (p) => p.name == json['phase'],
        orElse: () => TournamentPhase.registration,
      ),
      format: TournamentFormat.values.firstWhere(
        (f) => f.name == json['format'],
        orElse: () => TournamentFormat.singleElimination,
      ),
      difficulty: json['difficulty'] as String? ?? 'normal',
      variant: json['variant'] as String? ?? 'standard',
      maxPlayers: json['maxPlayers'] as int? ?? 8,
      playerIds: (json['playerIds'] as List<dynamic>?)?.cast<String>() ?? const [],
      matches: (json['matches'] as List<dynamic>?)
              ?.map((m) => TournamentMatch.fromJson(m as Map<String, dynamic>))
              .toList() ??
          const [],
      currentRound: json['currentRound'] as int? ?? 0,
      totalRounds: json['totalRounds'] as int? ?? 3,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      entryFee: json['entryFee'] as int? ?? 0,
      prizeXP: (json['prizeXP'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(int.parse(k), v as int)) ??
          const {1: 500, 2: 300, 3: 150},
    );
  }
}
