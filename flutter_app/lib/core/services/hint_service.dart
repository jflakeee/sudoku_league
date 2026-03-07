/// Hint Service
///
/// Analyses the current board state and provides the best available hint.
/// Ported from `src/js/game/hints.js` — 8 strategies in priority order:
///
///  1. Last empty cell in a row
///  2. Last empty cell in a column
///  3. Last empty cell in a block
///  3.5. Last empty cell in a variant group
///  4. Hidden single (number has only one possible cell in a unit)
///  5. Naked single (cell with exactly one candidate)
///  6. Naked pair (two cells with identical 2-candidate sets)
///  7. Pointing pair (number restricted to one row/col in a block)
///  8. Fallback — reveal a random empty cell from the solution

import 'dart:math';

import 'package:sudoku_league/core/engine/board_config.dart' as engine;
import 'package:sudoku_league/core/engine/solver.dart' as solver;
import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

// ---------------------------------------------------------------------------
// Hint strategy enum
// ---------------------------------------------------------------------------

/// Types of hints ordered by educational value.
enum HintStrategy {
  lastInRow,
  lastInCol,
  lastInBlock,
  lastInVariantGroup,
  hiddenSingle,
  nakedSingle,
  nakedPair,
  pointingPair,
  direct,
}

// ---------------------------------------------------------------------------
// HintResult
// ---------------------------------------------------------------------------

/// Result of a hint computation.
class HintResult {
  /// Target row.
  final int row;

  /// Target column.
  final int col;

  /// The correct digit to place.
  final int value;

  /// Which strategy produced this hint.
  final HintStrategy strategy;

  /// Human-readable explanation (Korean).
  final String explanation;

  const HintResult({
    required this.row,
    required this.col,
    required this.value,
    required this.strategy,
    required this.explanation,
  });

  @override
  String toString() =>
      'HintResult($strategy, [$row,$col]=$value)';
}

// ---------------------------------------------------------------------------
// HintService
// ---------------------------------------------------------------------------

/// Stateless service that computes hints for a Sudoku board.
class HintService {
  const HintService();

  /// Find the best available hint for the current board state.
  ///
  /// [board] - Current board (0 = empty).
  /// [solution] - Complete solution.
  /// [boardSize] - Board dimension (4, 6, 9, 12, 16).
  /// [variant] - Variant key ('standard', 'diagonal', etc.).
  /// [useSmartHints] - Whether to use advanced strategies or just reveal.
  ///
  /// Returns `null` if the board is already complete.
  HintResult? findBestHint({
    required List<List<int>> board,
    required List<List<int>> solution,
    int boardSize = 9,
    String variant = 'standard',
    bool useSmartHints = true,
  }) {
    final bs = engine.BoardConfig.getBlockSize(boardSize);

    if (!useSmartHints) {
      return _findDirectReveal(board, solution, boardSize);
    }

    // 1. Last empty cell in a row
    final rowHint = _findLastInRow(board, solution, boardSize);
    if (rowHint != null) return rowHint;

    // 2. Last empty cell in a column
    final colHint = _findLastInCol(board, solution, boardSize);
    if (colHint != null) return colHint;

    // 3. Last empty cell in a block
    final blockHint = _findLastInBlock(board, solution, boardSize, bs);
    if (blockHint != null) return blockHint;

    // 3.5. Last empty cell in a variant-specific group
    if (variant != 'standard') {
      final variantRule = VariantRegistry.get(variant);
      if (variantRule != null) {
        final variantHint = _findLastInVariantGroup(
            board, solution, boardSize, variantRule);
        if (variantHint != null) return variantHint;
      }
    }

    // 4. Hidden single
    final hiddenHint =
        _findHiddenSingle(board, solution, boardSize, bs, variant);
    if (hiddenHint != null) return hiddenHint;

    // 5. Naked single
    final nakedHint =
        _findNakedSingle(board, solution, boardSize, bs, variant);
    if (nakedHint != null) return nakedHint;

    // 6. Naked pair
    final pairHint =
        _findNakedPair(board, solution, boardSize, bs, variant);
    if (pairHint != null) return pairHint;

    // 7. Pointing pair
    final pointingHint =
        _findPointingPair(board, solution, boardSize, bs, variant);
    if (pointingHint != null) return pointingHint;

    // 8. Fallback — reveal a random empty cell
    return _findDirectReveal(board, solution, boardSize);
  }

  /// Find the best hint AND generate an educational explanation in one call.
  ///
  /// Combines [findBestHint] and [HintExplanationService.generateExplanation]
  /// to avoid redundant strategy analysis.
  ({HintResult hint, dynamic explanation})? findBestHintWithExplanation({
    required List<List<int>> board,
    required List<List<int>> solution,
    required int boardSize,
    required String variant,
    bool useSmartHints = true,
    required dynamic Function(HintResult) buildExplanation,
  }) {
    final hint = findBestHint(
      board: board,
      solution: solution,
      boardSize: boardSize,
      variant: variant,
      useSmartHints: useSmartHints,
    );
    if (hint == null) return null;
    return (hint: hint, explanation: buildExplanation(hint));
  }

  // -----------------------------------------------------------------------
  // Strategy helpers
  // -----------------------------------------------------------------------

  /// Get candidates for a cell, respecting variant rules.
  Set<int> _getCandidates(
    List<List<int>> board,
    int row,
    int col,
    int boardSize,
    engine.BlockSize bs,
    String variant,
  ) {
    return solver.getCandidates(
      board, row, col,
      boardSize: boardSize,
      blockSize: bs,
      variant: variant,
      getExtraCells: VariantRegistry.getExtraCells,
    );
  }

  /// Scan every row for one with exactly one empty cell.
  HintResult? _findLastInRow(
    List<List<int>> board,
    List<List<int>> solution,
    int boardSize,
  ) {
    for (int r = 0; r < boardSize; r++) {
      int emptyCol = -1;
      int emptyCount = 0;

      for (int c = 0; c < boardSize; c++) {
        if (board[r][c] == 0) {
          emptyCol = c;
          emptyCount++;
          if (emptyCount > 1) break;
        }
      }

      if (emptyCount == 1) {
        final value = solution[r][emptyCol];
        return HintResult(
          row: r,
          col: emptyCol,
          value: value,
          strategy: HintStrategy.lastInRow,
          explanation: '${r + 1}행에 빈 칸이 하나 남았습니다. 정답은 $value입니다.',
        );
      }
    }
    return null;
  }

  /// Scan every column for one with exactly one empty cell.
  HintResult? _findLastInCol(
    List<List<int>> board,
    List<List<int>> solution,
    int boardSize,
  ) {
    for (int c = 0; c < boardSize; c++) {
      int emptyRow = -1;
      int emptyCount = 0;

      for (int r = 0; r < boardSize; r++) {
        if (board[r][c] == 0) {
          emptyRow = r;
          emptyCount++;
          if (emptyCount > 1) break;
        }
      }

      if (emptyCount == 1) {
        final value = solution[emptyRow][c];
        return HintResult(
          row: emptyRow,
          col: c,
          value: value,
          strategy: HintStrategy.lastInCol,
          explanation: '${c + 1}열에 빈 칸이 하나 남았습니다. 정답은 $value입니다.',
        );
      }
    }
    return null;
  }

  /// Scan every block for one with exactly one empty cell.
  HintResult? _findLastInBlock(
    List<List<int>> board,
    List<List<int>> solution,
    int boardSize,
    engine.BlockSize bs,
  ) {
    final blockRowCount = boardSize ~/ bs.rows;
    final blockColCount = boardSize ~/ bs.cols;

    for (int blockR = 0; blockR < blockRowCount; blockR++) {
      for (int blockC = 0; blockC < blockColCount; blockC++) {
        final startR = blockR * bs.rows;
        final startC = blockC * bs.cols;

        int emptyRow = -1;
        int emptyCol = -1;
        int emptyCount = 0;

        for (int r = startR; r < startR + bs.rows; r++) {
          for (int c = startC; c < startC + bs.cols; c++) {
            if (board[r][c] == 0) {
              emptyRow = r;
              emptyCol = c;
              emptyCount++;
              if (emptyCount > 1) break;
            }
          }
          if (emptyCount > 1) break;
        }

        if (emptyCount == 1) {
          final value = solution[emptyRow][emptyCol];
          return HintResult(
            row: emptyRow,
            col: emptyCol,
            value: value,
            strategy: HintStrategy.lastInBlock,
            explanation: '블록에 빈 칸이 하나 남았습니다. 정답은 $value입니다.',
          );
        }
      }
    }
    return null;
  }

  /// Scan variant-specific groups for one with exactly one empty cell.
  HintResult? _findLastInVariantGroup(
    List<List<int>> board,
    List<List<int>> solution,
    int boardSize,
    VariantRule variantRule,
  ) {
    final checkedGroups = <String>{};

    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        final extra = variantRule.getExtraCells(r, c, boardSize);
        if (extra.isEmpty) continue;

        // Build the full group (including this cell)
        final group = [CellPosition(r, c), ...extra];
        // Canonical key: sorted positions
        final key = (group.map((p) => p.row * boardSize + p.col).toList()
              ..sort())
            .join(',');
        if (checkedGroups.contains(key)) continue;
        checkedGroups.add(key);

        // Check if this group has exactly one empty cell
        int emptyRow = -1, emptyCol = -1, emptyCount = 0;
        for (final cell in group) {
          if (board[cell.row][cell.col] == 0) {
            emptyRow = cell.row;
            emptyCol = cell.col;
            emptyCount++;
            if (emptyCount > 1) break;
          }
        }

        if (emptyCount == 1) {
          final value = solution[emptyRow][emptyCol];
          return HintResult(
            row: emptyRow,
            col: emptyCol,
            value: value,
            strategy: HintStrategy.lastInVariantGroup,
            explanation:
                '${variantRule.label} 그룹에 빈 칸이 하나 남았습니다. 정답은 $value입니다.',
          );
        }
      }
    }
    return null;
  }

  /// Hidden single: a number has only one possible cell within a unit.
  HintResult? _findHiddenSingle(
    List<List<int>> board,
    List<List<int>> solution,
    int boardSize,
    engine.BlockSize bs,
    String variant,
  ) {
    // Helper to check a unit of cells for a hidden single
    HintResult? checkUnit(List<CellPosition> cells, String unitName) {
      for (int num = 1; num <= boardSize; num++) {
        // Skip if num already placed in this unit
        if (cells.any((c) => board[c.row][c.col] == num)) continue;

        // Find empty cells that can hold this number
        final possible = <CellPosition>[];
        for (final c in cells) {
          if (board[c.row][c.col] != 0) continue;
          final cands = _getCandidates(board, c.row, c.col, boardSize, bs, variant);
          if (cands.contains(num)) {
            possible.add(c);
          }
        }

        if (possible.length == 1) {
          final pos = possible[0];
          return HintResult(
            row: pos.row,
            col: pos.col,
            value: solution[pos.row][pos.col],
            strategy: HintStrategy.hiddenSingle,
            explanation: '이 $unitName에서 $num이(가) 들어갈 수 있는 위치는 이곳뿐입니다.',
          );
        }
      }
      return null;
    }

    // Check rows
    for (int r = 0; r < boardSize; r++) {
      final cells = [for (int c = 0; c < boardSize; c++) CellPosition(r, c)];
      final hint = checkUnit(cells, '${r + 1}행');
      if (hint != null) return hint;
    }

    // Check columns
    for (int c = 0; c < boardSize; c++) {
      final cells = [for (int r = 0; r < boardSize; r++) CellPosition(r, c)];
      final hint = checkUnit(cells, '${c + 1}열');
      if (hint != null) return hint;
    }

    // Check blocks
    final blockRowCount = boardSize ~/ bs.rows;
    final blockColCount = boardSize ~/ bs.cols;
    for (int br = 0; br < blockRowCount; br++) {
      for (int bc = 0; bc < blockColCount; bc++) {
        final cells = <CellPosition>[];
        final startR = br * bs.rows;
        final startC = bc * bs.cols;
        for (int r = startR; r < startR + bs.rows; r++) {
          for (int c = startC; c < startC + bs.cols; c++) {
            cells.add(CellPosition(r, c));
          }
        }
        final hint = checkUnit(cells, '블록');
        if (hint != null) return hint;
      }
    }

    return null;
  }

  /// Naked single: a cell with exactly one candidate.
  HintResult? _findNakedSingle(
    List<List<int>> board,
    List<List<int>> solution,
    int boardSize,
    engine.BlockSize bs,
    String variant,
  ) {
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (board[r][c] != 0) continue;

        final candidates = _getCandidates(board, r, c, boardSize, bs, variant);
        if (candidates.length == 1) {
          final value = candidates.first;
          return HintResult(
            row: r,
            col: c,
            value: value,
            strategy: HintStrategy.nakedSingle,
            explanation: '이 칸에 들어갈 수 있는 숫자는 $value 하나뿐입니다.',
          );
        }
      }
    }
    return null;
  }

  /// Naked pair: two cells in a unit with identical 2-candidate sets.
  HintResult? _findNakedPair(
    List<List<int>> board,
    List<List<int>> solution,
    int boardSize,
    engine.BlockSize bs,
    String variant,
  ) {
    final units = _getUnits(boardSize, bs);

    for (final unit in units) {
      // Get candidates for empty cells
      final cellCands = <_CellWithCandidates>[];
      for (final c in unit.cells) {
        if (board[c.row][c.col] != 0) continue;
        final cands = _getCandidates(board, c.row, c.col, boardSize, bs, variant);
        cellCands.add(_CellWithCandidates(c.row, c.col, cands));
      }

      // Find pairs: two cells with identical 2-element candidate sets
      for (int i = 0; i < cellCands.length; i++) {
        if (cellCands[i].cands.length != 2) continue;
        for (int j = i + 1; j < cellCands.length; j++) {
          if (cellCands[j].cands.length != 2) continue;

          final candsI = cellCands[i].cands.toList()..sort();
          final candsJ = cellCands[j].cands.toList()..sort();
          if (candsI[0] != candsJ[0] || candsI[1] != candsJ[1]) continue;

          // Found a naked pair — check if any other cell is affected
          final n1 = candsI[0];
          final n2 = candsI[1];
          for (final other in cellCands) {
            if ((other.row == cellCands[i].row &&
                    other.col == cellCands[i].col) ||
                (other.row == cellCands[j].row &&
                    other.col == cellCands[j].col)) {
              continue;
            }

            if (other.cands.contains(n1) || other.cands.contains(n2)) {
              return HintResult(
                row: other.row,
                col: other.col,
                value: solution[other.row][other.col],
                strategy: HintStrategy.nakedPair,
                explanation:
                    '${unit.name}에서 두 칸에만 $n1,$n2가 가능하여 다른 칸에서 제거할 수 있습니다.',
              );
            }
          }
        }
      }
    }
    return null;
  }

  /// Pointing pair: a number's candidates in a block are all in one row/col.
  HintResult? _findPointingPair(
    List<List<int>> board,
    List<List<int>> solution,
    int boardSize,
    engine.BlockSize bs,
    String variant,
  ) {
    final blockRowCount = boardSize ~/ bs.rows;
    final blockColCount = boardSize ~/ bs.cols;

    for (int br = 0; br < blockRowCount; br++) {
      for (int bc = 0; bc < blockColCount; bc++) {
        final startR = br * bs.rows;
        final startC = bc * bs.cols;

        for (int num = 1; num <= boardSize; num++) {
          // Find cells in this block that can hold num
          final possible = <CellPosition>[];
          for (int r = startR; r < startR + bs.rows; r++) {
            for (int c = startC; c < startC + bs.cols; c++) {
              if (board[r][c] != 0) continue;
              final cands =
                  _getCandidates(board, r, c, boardSize, bs, variant);
              if (cands.contains(num)) possible.add(CellPosition(r, c));
            }
          }

          if (possible.length < 2) continue;

          // Check if all in same row
          final allSameRow = possible.every((p) => p.row == possible[0].row);
          if (allSameRow) {
            final row = possible[0].row;
            for (int c = 0; c < boardSize; c++) {
              if (c >= startC && c < startC + bs.cols) continue;
              if (board[row][c] != 0) continue;
              final cands =
                  _getCandidates(board, row, c, boardSize, bs, variant);
              if (cands.contains(num)) {
                return HintResult(
                  row: row,
                  col: c,
                  value: solution[row][c],
                  strategy: HintStrategy.pointingPair,
                  explanation:
                      '블록에서 $num은(는) ${row + 1}행에만 가능하므로, 같은 행의 다른 칸에서 제거할 수 있습니다.',
                );
              }
            }
          }

          // Check if all in same column
          final allSameCol = possible.every((p) => p.col == possible[0].col);
          if (allSameCol) {
            final col = possible[0].col;
            for (int r = 0; r < boardSize; r++) {
              if (r >= startR && r < startR + bs.rows) continue;
              if (board[r][col] != 0) continue;
              final cands =
                  _getCandidates(board, r, col, boardSize, bs, variant);
              if (cands.contains(num)) {
                return HintResult(
                  row: r,
                  col: col,
                  value: solution[r][col],
                  strategy: HintStrategy.pointingPair,
                  explanation:
                      '블록에서 $num은(는) ${col + 1}열에만 가능하므로, 같은 열의 다른 칸에서 제거할 수 있습니다.',
                );
              }
            }
          }
        }
      }
    }
    return null;
  }

  /// Fallback: pick a random empty cell and reveal from solution.
  HintResult? _findDirectReveal(
    List<List<int>> board,
    List<List<int>> solution,
    int boardSize,
  ) {
    final emptyCells = <CellPosition>[];

    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (board[r][c] == 0) {
          emptyCells.add(CellPosition(r, c));
        }
      }
    }

    if (emptyCells.isEmpty) return null;

    final idx = Random().nextInt(emptyCells.length);
    final cell = emptyCells[idx];
    final value = solution[cell.row][cell.col];

    return HintResult(
      row: cell.row,
      col: cell.col,
      value: value,
      strategy: HintStrategy.direct,
      explanation: '이 칸의 정답은 $value입니다.',
    );
  }

  // -----------------------------------------------------------------------
  // Unit helpers
  // -----------------------------------------------------------------------

  /// Build all standard units (rows, columns, blocks) for iteration.
  List<_Unit> _getUnits(int boardSize, engine.BlockSize bs) {
    final units = <_Unit>[];

    // Rows
    for (int r = 0; r < boardSize; r++) {
      final cells = [for (int c = 0; c < boardSize; c++) CellPosition(r, c)];
      units.add(_Unit(cells, '${r + 1}행'));
    }

    // Columns
    for (int c = 0; c < boardSize; c++) {
      final cells = [for (int r = 0; r < boardSize; r++) CellPosition(r, c)];
      units.add(_Unit(cells, '${c + 1}열'));
    }

    // Blocks
    final blockRowCount = boardSize ~/ bs.rows;
    final blockColCount = boardSize ~/ bs.cols;
    for (int br = 0; br < blockRowCount; br++) {
      for (int bc = 0; bc < blockColCount; bc++) {
        final cells = <CellPosition>[];
        final startR = br * bs.rows;
        final startC = bc * bs.cols;
        for (int r = startR; r < startR + bs.rows; r++) {
          for (int c = startC; c < startC + bs.cols; c++) {
            cells.add(CellPosition(r, c));
          }
        }
        units.add(_Unit(cells, '블록'));
      }
    }

    return units;
  }
}

// ---------------------------------------------------------------------------
// Internal data classes
// ---------------------------------------------------------------------------

class _Unit {
  final List<CellPosition> cells;
  final String name;
  const _Unit(this.cells, this.name);
}

class _CellWithCandidates {
  final int row;
  final int col;
  final Set<int> cands;
  const _CellWithCandidates(this.row, this.col, this.cands);
}
