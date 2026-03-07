/// Common puzzle data interface shared by Board, GameRecord, and Puzzle.
///
/// Extracts the shared fields that represent the core puzzle structure.
/// This avoids field duplication across models that all describe a Sudoku puzzle.

import 'cage.dart';

/// Common interface for any object that contains Sudoku puzzle data.
abstract mixin class PuzzleDataMixin {
  /// The puzzle/board grid (0 = empty cell).
  List<List<int>> get puzzleBoard;

  /// The complete solution grid.
  List<List<int>> get puzzleSolution;

  /// Flags for pre-filled (given) cells.
  List<List<bool>> get puzzleGiven;

  /// Board dimension (4, 6, 9, 12, 16).
  int get puzzleBoardSize;

  /// Difficulty key ('easy', 'normal', 'hard', 'expert', 'master').
  String get puzzleDifficulty;

  /// Variant identifier ('standard', 'diagonal', etc.).
  String get puzzleVariant;

  /// Even/Odd constraint map (null for non-even-odd variants).
  List<List<int>>? get puzzleEvenOddMap;

  /// Killer cages (null for non-killer variants).
  List<Cage>? get puzzleCages;
}
