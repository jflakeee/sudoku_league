/// Sudoku Puzzle Generator
///
/// Generates valid Sudoku puzzles with a unique solution at the requested
/// difficulty level.
///
/// Algorithm:
///   1. Build a complete, valid board via backtracking with randomisation.
///   2. Remove cells one at a time (in random order), verifying after each
///      removal that the puzzle still has exactly one solution.
///   3. Stop removing when the target number of empty cells is reached.
///
/// Supports multiple board sizes (4x4, 6x6, 9x9, 12x12, 16x16)
/// and seeded random generation for reproducible puzzles.
///
/// Ported from `src/js/core/generator.js`.
library;

import 'dart:math';

import 'package:sudoku_league/core/models/cell.dart';

import 'board_config.dart';
import 'solver.dart';
import '../constants/game_constants.dart';

/// Result of puzzle generation.
class PuzzleData {
  /// The puzzle board with empty cells (0 = empty).
  final List<List<int>> board;

  /// The complete solution.
  final List<List<int>> solution;

  /// Mask indicating which cells are given (pre-filled).
  final List<List<bool>> given;

  /// Difficulty level used for generation.
  final String difficulty;

  /// Variant used for generation.
  final String variant;

  /// Even/odd parity map for the 'even-odd' variant.
  /// 0 = none, 1 = odd, 2 = even. Null for other variants.
  final List<List<int>>? evenOddMap;

  /// Cage definitions for the 'killer' variant.
  /// Null for other variants.
  final List<CageData>? cages;

  const PuzzleData({
    required this.board,
    required this.solution,
    required this.given,
    required this.difficulty,
    required this.variant,
    this.evenOddMap,
    this.cages,
  });
}

/// A killer sudoku cage: a group of cells with a target sum.
class CageData {
  final List<CellPosition> cells;
  final int sum;

  const CageData({required this.cells, required this.sum});
}

/// Generate a Sudoku puzzle at the given [difficulty] level.
///
/// [boardSize] determines the grid dimensions (4, 6, 9, 12, or 16).
/// [variant] identifies the game variant (default: 'standard').
/// [seed] enables deterministic generation for reproducible puzzles.
/// [getExtraCells] provides variant-specific peer cells for the solver.
///
/// Throws [ArgumentError] if [difficulty] is not recognized.
PuzzleData generatePuzzle(
  String difficulty, {
  int boardSize = 9,
  String variant = 'standard',
  int? seed,
  GetExtraCellsFn? getExtraCells,
}) {
  final random = seed != null ? Random(seed) : Random();
  final blockSize = BoardConfig.getBlockSize(boardSize);
  final extraCellsFn = getExtraCells ?? noExtraCells;

  // Resolve difficulty range
  final (minRemove, maxRemove) = BoardConfig.getEmptyCellRange(boardSize, difficulty);
  final cellsToRemove = _randomInt(random, minRemove, maxRemove);

  // 1. Generate a full valid board
  final solution = _generateCompleteBoard(
    boardSize: boardSize,
    blockSize: blockSize,
    variant: variant,
    random: random,
    getExtraCells: extraCellsFn,
  );

  // 2. Deep-copy for the player board, then remove cells
  final board = solution.map((row) => List<int>.from(row)).toList();
  _removeCells(
    board,
    cellsToRemove,
    boardSize: boardSize,
    blockSize: blockSize,
    variant: variant,
    random: random,
    getExtraCells: extraCellsFn,
  );

  // 3. Build the "given" mask
  final given = board
      .map((row) => row.map((cell) => cell != 0).toList())
      .toList();

  // 4. Generate variant-specific data
  List<List<int>>? evenOddMap;
  if (variant == 'even-odd') {
    evenOddMap = _generateEvenOddMap(solution, boardSize, random);
  }

  List<CageData>? cages;
  if (variant == 'killer') {
    cages = generateCages(solution, boardSize, random: random);
  }

  return PuzzleData(
    board: board,
    solution: solution,
    given: given,
    difficulty: difficulty,
    variant: variant,
    evenOddMap: evenOddMap,
    cages: cages,
  );
}

/// Pick a random integer in [min, max] (inclusive).
int _randomInt(Random random, int min, int max) {
  return min + random.nextInt(max - min + 1);
}

/// Shuffle a list in place using Fisher-Yates algorithm.
void _shuffle<T>(List<T> list, Random random) {
  for (int i = list.length - 1; i > 0; i--) {
    final j = random.nextInt(i + 1);
    final temp = list[i];
    list[i] = list[j];
    list[j] = temp;
  }
}

/// Create an empty board (all zeros).
List<List<int>> _createEmptyBoard(int boardSize) {
  return List.generate(
    boardSize,
    (_) => List<int>.filled(boardSize, 0),
  );
}

/// Generate a complete, valid Sudoku board using backtracking with
/// randomised candidate ordering.
List<List<int>> _generateCompleteBoard({
  required int boardSize,
  required BlockSize blockSize,
  required String variant,
  required Random random,
  required GetExtraCellsFn getExtraCells,
}) {
  final board = _createEmptyBoard(boardSize);
  final totalCells = boardSize * boardSize;

  bool fill(int pos) {
    if (pos == totalCells) return true;

    final row = pos ~/ boardSize;
    final col = pos % boardSize;

    // Try digits 1..boardSize in random order
    final nums = List.generate(boardSize, (i) => i + 1);
    _shuffle(nums, random);

    for (final num in nums) {
      if (isValid(
        board, row, col, num,
        boardSize: boardSize,
        blockSize: blockSize,
        variant: variant,
        getExtraCells: getExtraCells,
      )) {
        board[row][col] = num;
        if (fill(pos + 1)) return true;
        board[row][col] = 0;
      }
    }

    return false;
  }

  fill(0);
  return board;
}

/// Remove cells from a complete board to create a puzzle, ensuring that
/// the puzzle retains a unique solution after each removal.
///
/// Returns the actual number of cells removed.
int _removeCells(
  List<List<int>> board,
  int cellsToRemove, {
  required int boardSize,
  required BlockSize blockSize,
  required String variant,
  required Random random,
  required GetExtraCellsFn getExtraCells,
}) {
  final totalCells = boardSize * boardSize;

  // Build a list of all positions and shuffle them
  final positions = List.generate(totalCells, (i) {
    return CellPosition(i ~/ boardSize, i % boardSize);
  });
  _shuffle(positions, random);

  int removed = 0;

  for (final pos in positions) {
    if (removed >= cellsToRemove) break;

    final backup = board[pos.row][pos.col];
    if (backup == 0) continue; // Already removed

    board[pos.row][pos.col] = 0;

    // Verify that the puzzle still has exactly one solution
    if (countSolutions(
          board,
          boardSize: boardSize,
          blockSize: blockSize,
          limit: 2,
          variant: variant,
          getExtraCells: getExtraCells,
        ) !=
        1) {
      // Removal would create multiple solutions - put it back
      board[pos.row][pos.col] = backup;
      continue;
    }

    removed++;
  }

  return removed;
}

/// Generate cages for killer sudoku by grouping adjacent cells.
///
/// Each cage has 2-4 cells with a target sum computed from the [solution].
List<CageData> generateCages(
  List<List<int>> solution,
  int boardSize, {
  Random? random,
}) {
  random ??= Random();

  final assigned = List.generate(
    boardSize,
    (_) => List<bool>.filled(boardSize, false),
  );
  final cages = <CageData>[];

  // Shuffle all cell positions
  final allCells = List.generate(boardSize * boardSize, (i) {
    return CellPosition(i ~/ boardSize, i % boardSize);
  });
  _shuffle(allCells, random);

  for (final start in allCells) {
    if (assigned[start.row][start.col]) continue;

    // BFS to grow cage from start cell
    final cageSize = _randomInt(random, 2, 4);
    final cage = <CellPosition>[start];
    assigned[start.row][start.col] = true;

    final frontier = _getNeighbors(start.row, start.col, boardSize)
        .where((n) => !assigned[n.row][n.col])
        .toList();
    _shuffle(frontier, random);

    while (cage.length < cageSize && frontier.isNotEmpty) {
      final next = frontier.removeLast();
      if (assigned[next.row][next.col]) continue;

      cage.add(next);
      assigned[next.row][next.col] = true;

      // Add new neighbors to frontier
      final newNeighbors = _getNeighbors(next.row, next.col, boardSize)
          .where((n) => !assigned[n.row][n.col])
          .toList();
      _shuffle(newNeighbors, random);
      frontier.addAll(newNeighbors);
    }

    final sum = cage.fold<int>(
      0,
      (s, c) => s + solution[c.row][c.col],
    );
    cages.add(CageData(cells: cage, sum: sum));
  }

  return cages;
}

/// Get orthogonally adjacent cells.
List<CellPosition> _getNeighbors(int row, int col, int boardSize) {
  const dirs = [(-1, 0), (1, 0), (0, -1), (0, 1)];
  return dirs
      .map((d) => CellPosition(row + d.$1, col + d.$2))
      .where((c) =>
          c.row >= 0 && c.row < boardSize && c.col >= 0 && c.col < boardSize)
      .toList();
}

/// Generate an even/odd constraint map from the solution.
///
/// Marks approximately 35% of all cells with their parity
/// (1 = odd, 2 = even, 0 = no marker).
List<List<int>> _generateEvenOddMap(
  List<List<int>> solution,
  int boardSize,
  Random random,
) {
  final map = List.generate(
    boardSize,
    (_) => List<int>.filled(boardSize, 0),
  );

  for (int r = 0; r < boardSize; r++) {
    for (int c = 0; c < boardSize; c++) {
      if (random.nextDouble() < kEvenOddMarkProbability) {
        map[r][c] = solution[r][c] % 2 == 0
            ? kParityEven
            : kParityOdd;
      }
    }
  }

  return map;
}
