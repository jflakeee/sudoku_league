/// Sudoku Input Validator
///
/// Provides move validation, conflict detection, and cell-group helpers
/// for the game engine. Supports multiple board sizes and variants.
///
/// Ported from `src/js/core/validator.js`.
library;

import 'package:sudoku_league/core/models/cell.dart';

import 'board_config.dart';
import 'solver.dart' show GetExtraCellsFn, noExtraCells;

/// Result of a move validation.
class MoveValidation {
  /// Whether the placed number matches the solution.
  final bool valid;

  /// Whether the board is now fully complete.
  final bool complete;

  const MoveValidation({required this.valid, required this.complete});
}

/// Get all cell positions in the given [row].
List<CellPosition> getRowCells(int row, {int boardSize = 9}) {
  return List.generate(boardSize, (c) => CellPosition(row, c));
}

/// Get all cell positions in the given [col].
List<CellPosition> getColCells(int col, {int boardSize = 9}) {
  return List.generate(boardSize, (r) => CellPosition(r, col));
}

/// Get all cell positions in the block that contains ([row], [col]).
List<CellPosition> getBlockCells(
  int row,
  int col, {
  int boardSize = 9,
  BlockSize? blockSize,
}) {
  blockSize ??= BoardConfig.getBlockSize(boardSize);

  final cells = <CellPosition>[];
  final blockRow = (row ~/ blockSize.rows) * blockSize.rows;
  final blockCol = (col ~/ blockSize.cols) * blockSize.cols;

  for (int r = blockRow; r < blockRow + blockSize.rows; r++) {
    for (int c = blockCol; c < blockCol + blockSize.cols; c++) {
      cells.add(CellPosition(r, c));
    }
  }

  return cells;
}

/// Get all cells on the same diagonal(s) as ([row], [col]).
///
/// Returns cells from the main diagonal (row == col) and/or anti-diagonal
/// (row + col == boardSize - 1) if the cell lies on them.
/// Includes the cell itself in the result for highlighting purposes.
///
/// Uses [getExtraCells] to obtain variant-specific diagonal cells,
/// then prepends the cell itself (matching web app behavior).
List<CellPosition> getDiagonalCells(
  int row,
  int col, {
  int boardSize = 9,
  GetExtraCellsFn getExtraCells = noExtraCells,
}) {
  final extra = getExtraCells('diagonal', row, col, boardSize);
  if (extra.isEmpty) return [];
  // getExtraCells excludes the cell itself; getDiagonalCells includes it
  return [CellPosition(row, col), ...extra];
}

/// Find all cells that conflict with placing [num] at ([row], [col]).
///
/// A conflict means another cell in the same row, column, block,
/// or variant-specific group already contains the same number.
/// The target cell itself is never included in the result.
///
/// [extraData] is passed through to [getExtraCells] for variant-specific
/// data (e.g., cages for killer sudoku). Currently unused in the callback
/// signature but reserved for future extension.
List<CellPosition> checkConflicts(
  List<List<int>> board,
  int row,
  int col,
  int num, {
  int boardSize = 9,
  BlockSize? blockSize,
  String variant = 'standard',
  GetExtraCellsFn getExtraCells = noExtraCells,
  Object? extraData,
}) {
  blockSize ??= BoardConfig.getBlockSize(boardSize);

  if (num < 1 || num > boardSize) return [];

  final conflicts = <CellPosition>[];
  final seen = <int>{};

  void check(int r, int c) {
    if (r == row && c == col) return;
    final key = r * boardSize + c;
    if (seen.contains(key)) return;
    if (board[r][c] == num) {
      seen.add(key);
      conflicts.add(CellPosition(r, c));
    }
  }

  // Row
  for (int c = 0; c < boardSize; c++) {
    check(row, c);
  }

  // Column
  for (int r = 0; r < boardSize; r++) {
    check(r, col);
  }

  // Block
  final blockRow = (row ~/ blockSize.rows) * blockSize.rows;
  final blockCol = (col ~/ blockSize.cols) * blockSize.cols;
  for (int r = blockRow; r < blockRow + blockSize.rows; r++) {
    for (int c = blockCol; c < blockCol + blockSize.cols; c++) {
      check(r, c);
    }
  }

  // Variant-specific extra cells
  final extraCells = getExtraCells(variant, row, col, boardSize);
  for (final cell in extraCells) {
    check(cell.row, cell.col);
  }

  return conflicts;
}

/// Validate a player's move by comparing it to the known [solution].
///
/// Returns a [MoveValidation] indicating whether the move is correct
/// and whether it completes the board.
///
/// Note: the [board] is temporarily mutated to check completion,
/// then restored to its original state.
MoveValidation validateMove(
  List<List<int>> board,
  List<List<int>> solution,
  int row,
  int col,
  int num, {
  int boardSize = 9,
}) {
  final valid = solution[row][col] == num;

  bool complete = false;
  if (valid) {
    // Temporarily place the number to check completion
    final prev = board[row][col];
    board[row][col] = num;
    complete = isBoardComplete(board, solution, boardSize: boardSize);
    board[row][col] = prev;
  }

  return MoveValidation(valid: valid, complete: complete);
}

/// Check whether every cell on the [board] matches the [solution].
bool isBoardComplete(
  List<List<int>> board,
  List<List<int>> solution, {
  int boardSize = 9,
}) {
  for (int r = 0; r < boardSize; r++) {
    for (int c = 0; c < boardSize; c++) {
      if (board[r][c] != solution[r][c]) {
        return false;
      }
    }
  }
  return true;
}
