/// Game history record model.
///
/// Stored in the game history archive (max 200 entries).
/// Contains enough data to replay a completed game.

import 'cage.dart';
import 'puzzle_data.dart';

class GameRecord with PuzzleDataMixin {
  /// Unique identifier (typically a UUID or timestamp-based id).
  final String id;

  /// ISO timestamp when the game was completed.
  final String completedAt;

  /// Difficulty key ('easy', 'normal', 'hard', 'expert', 'master').
  final String difficulty;

  /// Game mode ('classic', 'timeAttack').
  final String mode;

  /// Variant ('standard', 'diagonal', etc.).
  final String variant;

  /// Board size (4, 6, 9, 12, 16).
  final int boardSize;

  /// Final score.
  final int score;

  /// Number of mistakes made.
  final int mistakes;

  /// Time taken in seconds.
  final int time;

  /// Whether the game was won (completed successfully).
  final bool won;

  /// The initial puzzle board (for replay).
  final List<List<int>>? puzzle;

  /// The complete solution (for replay).
  final List<List<int>>? solution;

  /// Given cell flags (for replay).
  final List<List<bool>>? given;

  /// Even/odd map if applicable.
  final List<List<int>>? evenOddMap;

  /// Killer cages serialised data if applicable.
  final List<Map<String, dynamic>>? cagesData;

  /// ISO date string for daily challenge games.
  final String? dailyDate;

  /// XP earned from this game.
  final int xpEarned;

  const GameRecord({
    required this.id,
    required this.completedAt,
    required this.difficulty,
    this.mode = 'classic',
    this.variant = 'standard',
    this.boardSize = 9,
    this.score = 0,
    this.mistakes = 0,
    this.time = 0,
    this.won = false,
    this.puzzle,
    this.solution,
    this.given,
    this.evenOddMap,
    this.cagesData,
    this.dailyDate,
    this.xpEarned = 0,
  });

  GameRecord copyWith({
    String? id,
    String? completedAt,
    String? difficulty,
    String? mode,
    String? variant,
    int? boardSize,
    int? score,
    int? mistakes,
    int? time,
    bool? won,
    List<List<int>>? puzzle,
    List<List<int>>? solution,
    List<List<bool>>? given,
    List<List<int>>? evenOddMap,
    List<Map<String, dynamic>>? cagesData,
    String? dailyDate,
    int? xpEarned,
    bool clearDailyDate = false,
  }) {
    return GameRecord(
      id: id ?? this.id,
      completedAt: completedAt ?? this.completedAt,
      difficulty: difficulty ?? this.difficulty,
      mode: mode ?? this.mode,
      variant: variant ?? this.variant,
      boardSize: boardSize ?? this.boardSize,
      score: score ?? this.score,
      mistakes: mistakes ?? this.mistakes,
      time: time ?? this.time,
      won: won ?? this.won,
      puzzle: puzzle ?? this.puzzle,
      solution: solution ?? this.solution,
      given: given ?? this.given,
      evenOddMap: evenOddMap ?? this.evenOddMap,
      cagesData: cagesData ?? this.cagesData,
      dailyDate: clearDailyDate ? null : (dailyDate ?? this.dailyDate),
      xpEarned: xpEarned ?? this.xpEarned,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'completedAt': completedAt,
        'difficulty': difficulty,
        'mode': mode,
        'variant': variant,
        'boardSize': boardSize,
        'score': score,
        'mistakes': mistakes,
        'time': time,
        'won': won,
        if (puzzle != null)
          'puzzle': puzzle!.map((r) => List<int>.from(r)).toList(),
        if (solution != null)
          'solution': solution!.map((r) => List<int>.from(r)).toList(),
        if (given != null)
          'given': given!.map((r) => List<bool>.from(r)).toList(),
        if (evenOddMap != null)
          'evenOddMap': evenOddMap!.map((r) => List<int>.from(r)).toList(),
        if (cagesData != null) 'cages': cagesData,
        if (dailyDate != null) 'dailyDate': dailyDate,
        'xpEarned': xpEarned,
      };

  factory GameRecord.fromJson(Map<String, dynamic> json) {
    return GameRecord(
      id: json['id'] as String? ?? '',
      completedAt: json['completedAt'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'easy',
      mode: json['mode'] as String? ?? 'classic',
      variant: json['variant'] as String? ?? 'standard',
      boardSize: json['boardSize'] as int? ?? 9,
      score: json['score'] as int? ?? 0,
      mistakes: json['mistakes'] as int? ?? 0,
      time: json['time'] as int? ?? 0,
      won: json['won'] as bool? ?? false,
      puzzle: json['puzzle'] != null
          ? (json['puzzle'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<int>())
              .toList()
          : null,
      solution: json['solution'] != null
          ? (json['solution'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<int>())
              .toList()
          : null,
      given: json['given'] != null
          ? (json['given'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<bool>())
              .toList()
          : null,
      evenOddMap: json['evenOddMap'] != null
          ? (json['evenOddMap'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<int>())
              .toList()
          : null,
      cagesData: json['cages'] != null
          ? (json['cages'] as List<dynamic>)
              .map((c) => Map<String, dynamic>.from(c as Map))
              .toList()
          : null,
      dailyDate: json['dailyDate'] as String?,
      xpEarned: json['xpEarned'] as int? ?? 0,
    );
  }

  // ---------------------------------------------------------------------------
  // PuzzleData interface
  // ---------------------------------------------------------------------------

  @override
  List<List<int>> get puzzleBoard => puzzle ?? [];
  @override
  List<List<int>> get puzzleSolution => solution ?? [];
  @override
  List<List<bool>> get puzzleGiven => given ?? [];
  @override
  int get puzzleBoardSize => boardSize;
  @override
  String get puzzleDifficulty => difficulty;
  @override
  String get puzzleVariant => variant;
  @override
  List<List<int>>? get puzzleEvenOddMap => evenOddMap;
  @override
  List<Cage>? get puzzleCages => cagesData
      ?.map((c) => Cage.fromJson(c))
      .toList();

  @override
  String toString() =>
      'GameRecord($id, $difficulty, $variant, score=$score, won=$won)';
}
