/// Model for educational hint explanations.
///
/// Wraps a [HintResult] with detailed explanation text, strategy names
/// in both English and Korean, and related cells for visual highlighting.

import '../services/hint_service.dart';
import 'cell.dart';

/// Educational explanation for a hint result.
class HintExplanation {
  /// Which strategy produced this hint.
  final HintStrategy strategy;

  /// English strategy name (e.g., "Hidden Single").
  final String strategyName;

  /// Korean strategy name (e.g., "히든 싱글").
  final String strategyNameKo;

  /// Detailed educational explanation of why this cell has this value.
  final String explanation;

  /// Cells to highlight to illustrate the logic.
  final List<CellPosition> relatedCells;

  /// The number involved in the hint (if applicable).
  final int? relatedNumber;

  /// The target cell position.
  final CellPosition targetCell;

  /// The correct value for the target cell.
  final int targetValue;

  const HintExplanation({
    required this.strategy,
    required this.strategyName,
    required this.strategyNameKo,
    required this.explanation,
    required this.relatedCells,
    required this.targetCell,
    required this.targetValue,
    this.relatedNumber,
  });

  /// Create a HintExplanation from a HintResult with board context.
  factory HintExplanation.fromHintResult({
    required HintResult result,
    required List<List<int>> board,
    required int boardSize,
  }) {
    final names = _strategyNames[result.strategy]!;
    final targetCell = CellPosition(result.row, result.col);

    // Compute related cells based on strategy
    final relatedCells = _computeRelatedCells(
      result: result,
      board: board,
      boardSize: boardSize,
    );

    return HintExplanation(
      strategy: result.strategy,
      strategyName: names.en,
      strategyNameKo: names.ko,
      explanation: result.explanation,
      relatedCells: relatedCells,
      targetCell: targetCell,
      targetValue: result.value,
      relatedNumber: result.value,
    );
  }

  /// Compute which cells are related to this hint for highlighting.
  static List<CellPosition> _computeRelatedCells({
    required HintResult result,
    required List<List<int>> board,
    required int boardSize,
  }) {
    final cells = <CellPosition>[];

    switch (result.strategy) {
      case HintStrategy.lastInRow:
        // All filled cells in the same row
        for (int c = 0; c < boardSize; c++) {
          if (board[result.row][c] != 0 && c != result.col) {
            cells.add(CellPosition(result.row, c));
          }
        }

      case HintStrategy.lastInCol:
        // All filled cells in the same column
        for (int r = 0; r < boardSize; r++) {
          if (board[r][result.col] != 0 && r != result.row) {
            cells.add(CellPosition(r, result.col));
          }
        }

      case HintStrategy.lastInBlock:
        // All filled cells in the same block
        final blockRows = _getBlockRows(boardSize);
        final blockCols = _getBlockCols(boardSize);
        final startR = (result.row ~/ blockRows) * blockRows;
        final startC = (result.col ~/ blockCols) * blockCols;
        for (int r = startR; r < startR + blockRows; r++) {
          for (int c = startC; c < startC + blockCols; c++) {
            if (board[r][c] != 0 && !(r == result.row && c == result.col)) {
              cells.add(CellPosition(r, c));
            }
          }
        }

      case HintStrategy.lastInVariantGroup:
        // Cannot determine variant group cells without variant info;
        // include row + col as fallback
        for (int c = 0; c < boardSize; c++) {
          if (board[result.row][c] != 0 && c != result.col) {
            cells.add(CellPosition(result.row, c));
          }
        }

      case HintStrategy.hiddenSingle:
        // Show the row/col/block that constrains the number
        for (int c = 0; c < boardSize; c++) {
          if (board[result.row][c] != 0 && c != result.col) {
            cells.add(CellPosition(result.row, c));
          }
        }
        for (int r = 0; r < boardSize; r++) {
          if (board[r][result.col] != 0 && r != result.row) {
            cells.add(CellPosition(r, result.col));
          }
        }

      case HintStrategy.nakedSingle:
        // Show all peers that eliminate candidates
        for (int c = 0; c < boardSize; c++) {
          if (board[result.row][c] != 0 && c != result.col) {
            cells.add(CellPosition(result.row, c));
          }
        }
        for (int r = 0; r < boardSize; r++) {
          if (board[r][result.col] != 0 && r != result.row) {
            cells.add(CellPosition(r, result.col));
          }
        }
        final blockRows = _getBlockRows(boardSize);
        final blockCols = _getBlockCols(boardSize);
        final sr = (result.row ~/ blockRows) * blockRows;
        final sc = (result.col ~/ blockCols) * blockCols;
        for (int r = sr; r < sr + blockRows; r++) {
          for (int c = sc; c < sc + blockCols; c++) {
            if (board[r][c] != 0 && !(r == result.row && c == result.col)) {
              final pos = CellPosition(r, c);
              if (!cells.any((p) => p.row == pos.row && p.col == pos.col)) {
                cells.add(pos);
              }
            }
          }
        }

      case HintStrategy.nakedPair:
      case HintStrategy.pointingPair:
        // For pair strategies, show the row and column peers
        for (int c = 0; c < boardSize; c++) {
          if (board[result.row][c] != 0 && c != result.col) {
            cells.add(CellPosition(result.row, c));
          }
        }
        for (int r = 0; r < boardSize; r++) {
          if (board[r][result.col] != 0 && r != result.row) {
            cells.add(CellPosition(r, result.col));
          }
        }

      case HintStrategy.direct:
        // No related cells for direct reveal
        break;
    }

    return cells;
  }

  static int _getBlockRows(int boardSize) {
    switch (boardSize) {
      case 4: return 2;
      case 6: return 2;
      case 9: return 3;
      case 12: return 3;
      case 16: return 4;
      default: return 3;
    }
  }

  static int _getBlockCols(int boardSize) {
    switch (boardSize) {
      case 4: return 2;
      case 6: return 3;
      case 9: return 3;
      case 12: return 4;
      case 16: return 4;
      default: return 3;
    }
  }

  @override
  String toString() =>
      'HintExplanation($strategyName, target=$targetCell, value=$targetValue)';
}

/// Strategy name pair (English / Korean).
class _StrategyNamePair {
  final String en;
  final String ko;
  const _StrategyNamePair(this.en, this.ko);
}

/// Mapping of strategy enum to display names.
const Map<HintStrategy, _StrategyNamePair> _strategyNames = {
  HintStrategy.lastInRow: _StrategyNamePair('Last In Row', '마지막 빈칸 (행)'),
  HintStrategy.lastInCol: _StrategyNamePair('Last In Column', '마지막 빈칸 (열)'),
  HintStrategy.lastInBlock: _StrategyNamePair('Last In Block', '마지막 빈칸 (블록)'),
  HintStrategy.lastInVariantGroup: _StrategyNamePair('Last In Group', '마지막 빈칸 (그룹)'),
  HintStrategy.hiddenSingle: _StrategyNamePair('Hidden Single', '히든 싱글'),
  HintStrategy.nakedSingle: _StrategyNamePair('Naked Single', '네이키드 싱글'),
  HintStrategy.nakedPair: _StrategyNamePair('Naked Pair', '네이키드 페어'),
  HintStrategy.pointingPair: _StrategyNamePair('Pointing Pair', '포인팅 페어'),
  HintStrategy.direct: _StrategyNamePair('Direct Reveal', '정답 공개'),
};
