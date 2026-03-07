/// Generated puzzle data model.
///
/// Represents the output of the puzzle generator, containing the initial
/// board state, solution, given-cell flags, and variant-specific data.

import 'cage.dart';
import 'puzzle_data.dart';

/// Data produced by the puzzle generator.
class Puzzle with PuzzleDataMixin {
  /// The initial board with some cells pre-filled (0 = blank).
  final List<List<int>> board;

  /// The complete solution.
  final List<List<int>> solution;

  /// True for cells that are pre-filled (given / immutable).
  final List<List<bool>> given;

  /// Difficulty key used during generation.
  final String difficulty;

  /// Board dimension (4, 6, 9, 12, 16).
  final int boardSize;

  /// Variant identifier ('standard', 'diagonal', etc.).
  final String variant;

  /// Even/Odd constraint map for even-odd variant (0=none, 1=odd, 2=even).
  /// Null for non-even-odd variants.
  final List<List<int>>? evenOddMap;

  /// Killer cages for killer variant. Null for non-killer variants.
  final List<Cage>? cages;

  const Puzzle({
    required this.board,
    required this.solution,
    required this.given,
    required this.difficulty,
    required this.boardSize,
    this.variant = 'standard',
    this.evenOddMap,
    this.cages,
  });

  Puzzle copyWith({
    List<List<int>>? board,
    List<List<int>>? solution,
    List<List<bool>>? given,
    String? difficulty,
    int? boardSize,
    String? variant,
    List<List<int>>? evenOddMap,
    List<Cage>? cages,
  }) {
    return Puzzle(
      board: board ?? this.board,
      solution: solution ?? this.solution,
      given: given ?? this.given,
      difficulty: difficulty ?? this.difficulty,
      boardSize: boardSize ?? this.boardSize,
      variant: variant ?? this.variant,
      evenOddMap: evenOddMap ?? this.evenOddMap,
      cages: cages ?? this.cages,
    );
  }

  Map<String, dynamic> toJson() => {
        'board': board.map((r) => List<int>.from(r)).toList(),
        'solution': solution.map((r) => List<int>.from(r)).toList(),
        'given': given.map((r) => List<bool>.from(r)).toList(),
        'difficulty': difficulty,
        'boardSize': boardSize,
        'variant': variant,
        if (evenOddMap != null)
          'evenOddMap': evenOddMap!.map((r) => List<int>.from(r)).toList(),
        if (cages != null) 'cages': cages!.map((c) => c.toJson()).toList(),
      };

  factory Puzzle.fromJson(Map<String, dynamic> json) {
    final boardSize = json['boardSize'] as int? ?? 9;
    return Puzzle(
      board: (json['board'] as List<dynamic>)
          .map((r) => (r as List<dynamic>).cast<int>())
          .toList(),
      solution: (json['solution'] as List<dynamic>)
          .map((r) => (r as List<dynamic>).cast<int>())
          .toList(),
      given: (json['given'] as List<dynamic>)
          .map((r) => (r as List<dynamic>).cast<bool>())
          .toList(),
      difficulty: json['difficulty'] as String? ?? 'easy',
      boardSize: boardSize,
      variant: json['variant'] as String? ?? 'standard',
      evenOddMap: json['evenOddMap'] != null
          ? (json['evenOddMap'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<int>())
              .toList()
          : null,
      cages: json['cages'] != null
          ? (json['cages'] as List<dynamic>)
              .map((c) => Cage.fromJson(c as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // PuzzleData interface
  // ---------------------------------------------------------------------------

  @override
  List<List<int>> get puzzleBoard => board;
  @override
  List<List<int>> get puzzleSolution => solution;
  @override
  List<List<bool>> get puzzleGiven => given;
  @override
  int get puzzleBoardSize => boardSize;
  @override
  String get puzzleDifficulty => difficulty;
  @override
  String get puzzleVariant => variant;
  @override
  List<List<int>>? get puzzleEvenOddMap => evenOddMap;
  @override
  List<Cage>? get puzzleCages => cages;

  @override
  String toString() =>
      'Puzzle(${boardSize}x$boardSize, $difficulty, $variant)';
}
