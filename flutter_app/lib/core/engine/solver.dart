/// Sudoku Solver
///
/// Backtracking-based solver with MRV (Minimum Remaining Values) heuristic.
/// Board representation: `List<List<int>>` where 0 = empty cell.
/// Supports multiple board sizes (4x4, 6x6, 9x9, 12x12, 16x16).
///
/// Ported from `src/js/core/solver.js`.
library;

import 'package:sudoku_league/core/models/cell.dart';

import 'board_config.dart';

/// Re-export CellPosition so downstream files can import from solver.dart.
export 'package:sudoku_league/core/models/cell.dart' show CellPosition;

/// Callback type for variant-specific extra cells.
///
/// Given a variant name, row, col, and boardSize, returns a list of
/// additional cell positions that must not contain duplicate values
/// (e.g., diagonal cells, anti-knight cells).
typedef GetExtraCellsFn = List<CellPosition> Function(
  String variant,
  int row,
  int col,
  int boardSize,
);

/// Default implementation that returns no extra cells (standard variant).
List<CellPosition> noExtraCells(String variant, int row, int col, int boardSize) {
  return const [];
}

/// Check whether placing [num] at ([row], [col]) is valid according to
/// standard Sudoku rules (no duplicate in row, column, or block),
/// plus any variant-specific constraints.
///
/// [board] is the current puzzle state (0 = empty).
/// [blockSize] is resolved from [boardSize] if null.
/// [variant] identifies the game variant (default: 'standard').
/// [getExtraCells] provides variant-specific peer cells.
bool isValid(
  List<List<int>> board,
  int row,
  int col,
  int num, {
  int boardSize = 9,
  BlockSize? blockSize,
  String variant = 'standard',
  GetExtraCellsFn getExtraCells = noExtraCells,
}) {
  blockSize ??= BoardConfig.getBlockSize(boardSize);

  // Check row
  for (int c = 0; c < boardSize; c++) {
    if (board[row][c] == num) return false;
  }

  // Check column
  for (int r = 0; r < boardSize; r++) {
    if (board[r][col] == num) return false;
  }

  // Check block
  final blockRow = (row ~/ blockSize.rows) * blockSize.rows;
  final blockCol = (col ~/ blockSize.cols) * blockSize.cols;
  for (int r = blockRow; r < blockRow + blockSize.rows; r++) {
    for (int c = blockCol; c < blockCol + blockSize.cols; c++) {
      if (board[r][c] == num) return false;
    }
  }

  // Variant-specific extra cells
  final extraCells = getExtraCells(variant, row, col, boardSize);
  for (final cell in extraCells) {
    if (board[cell.row][cell.col] == num) return false;
  }

  return true;
}

/// Get the set of valid candidate numbers for a given empty cell.
///
/// Returns an empty set if the cell is already filled.
Set<int> getCandidates(
  List<List<int>> board,
  int row,
  int col, {
  int boardSize = 9,
  BlockSize? blockSize,
  String variant = 'standard',
  GetExtraCellsFn getExtraCells = noExtraCells,
}) {
  blockSize ??= BoardConfig.getBlockSize(boardSize);

  final candidates = <int>{};

  if (board[row][col] != 0) return candidates;

  for (int num = 1; num <= boardSize; num++) {
    if (isValid(
      board, row, col, num,
      boardSize: boardSize,
      blockSize: blockSize,
      variant: variant,
      getExtraCells: getExtraCells,
    )) {
      candidates.add(num);
    }
  }

  return candidates;
}

/// Find the empty cell with the fewest candidates (MRV heuristic).
///
/// Returns `null` if there are no empty cells.
CellPosition? _findBestEmptyCell(
  List<List<int>> board, {
  required int boardSize,
  required BlockSize blockSize,
  required String variant,
  required GetExtraCellsFn getExtraCells,
}) {
  CellPosition? bestCell;
  int minCandidates = boardSize + 1;

  for (int r = 0; r < boardSize; r++) {
    for (int c = 0; c < boardSize; c++) {
      if (board[r][c] == 0) {
        final count = getCandidates(
          board, r, c,
          boardSize: boardSize,
          blockSize: blockSize,
          variant: variant,
          getExtraCells: getExtraCells,
        ).length;
        if (count < minCandidates) {
          minCandidates = count;
          bestCell = CellPosition(r, c);
          // Can't do better than 1
          if (count == 1) return bestCell;
        }
      }
    }
  }

  return bestCell;
}

/// Solve a Sudoku puzzle using backtracking with MRV heuristic.
///
/// Returns a deep copy of the solved board, or `null` if no solution exists.
/// The input [board] is NOT modified.
List<List<int>>? solve(
  List<List<int>> board, {
  int boardSize = 9,
  BlockSize? blockSize,
  String variant = 'standard',
  GetExtraCellsFn getExtraCells = noExtraCells,
}) {
  blockSize ??= BoardConfig.getBlockSize(boardSize);

  // Deep copy
  final copy = board.map((row) => List<int>.from(row)).toList();

  if (_solveInPlace(
    copy,
    boardSize: boardSize,
    blockSize: blockSize,
    variant: variant,
    getExtraCells: getExtraCells,
  )) {
    return copy;
  }

  return null;
}

/// Internal recursive solver that mutates the board in place.
bool _solveInPlace(
  List<List<int>> board, {
  required int boardSize,
  required BlockSize blockSize,
  required String variant,
  required GetExtraCellsFn getExtraCells,
}) {
  final cell = _findBestEmptyCell(
    board,
    boardSize: boardSize,
    blockSize: blockSize,
    variant: variant,
    getExtraCells: getExtraCells,
  );

  // No empty cell means the puzzle is complete
  if (cell == null) return true;

  final candidates = getCandidates(
    board, cell.row, cell.col,
    boardSize: boardSize,
    blockSize: blockSize,
    variant: variant,
    getExtraCells: getExtraCells,
  );

  for (final num in candidates) {
    board[cell.row][cell.col] = num;

    if (_solveInPlace(
      board,
      boardSize: boardSize,
      blockSize: blockSize,
      variant: variant,
      getExtraCells: getExtraCells,
    )) {
      return true;
    }

    board[cell.row][cell.col] = 0;
  }

  return false;
}

/// Count the number of solutions for a given board, stopping early
/// once the count reaches [limit].
///
/// Used to verify puzzle uniqueness (a proper Sudoku puzzle must have
/// exactly 1 solution).
///
/// The input [board] is NOT modified.
int countSolutions(
  List<List<int>> board, {
  int boardSize = 9,
  BlockSize? blockSize,
  int limit = 2,
  String variant = 'standard',
  GetExtraCellsFn getExtraCells = noExtraCells,
}) {
  final bs = blockSize ?? BoardConfig.getBlockSize(boardSize);

  // Deep copy to avoid mutating the original
  final copy = board.map((row) => List<int>.from(row)).toList();
  int count = 0;

  void countRecursive(List<List<int>> b) {
    if (count >= limit) return;

    final cell = _findBestEmptyCell(
      b,
      boardSize: boardSize,
      blockSize: bs,
      variant: variant,
      getExtraCells: getExtraCells,
    );

    // No empty cell — found a complete valid solution
    if (cell == null) {
      count++;
      return;
    }

    final candidates = getCandidates(
      b, cell.row, cell.col,
      boardSize: boardSize,
      blockSize: bs,
      variant: variant,
      getExtraCells: getExtraCells,
    );

    for (final num in candidates) {
      if (count >= limit) return;

      b[cell.row][cell.col] = num;
      countRecursive(b);
      b[cell.row][cell.col] = 0;
    }
  }

  countRecursive(copy);
  return count;
}
