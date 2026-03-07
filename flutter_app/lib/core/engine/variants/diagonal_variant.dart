/// Diagonal Sudoku variant — main and anti-diagonal constraints.
///
/// Cells on the main diagonal (row == col) and the anti-diagonal
/// (row + col == boardSize - 1) must each contain unique digits.
/// Supports all board sizes (4, 6, 9, 12, 16).

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class DiagonalVariant extends VariantRule {
  @override
  String get key => 'diagonal';

  @override
  String get label => '대각선';

  @override
  String get description => '주대각선, 부대각선에 각 숫자 1회';

  @override
  List<int> get supportedSizes => const [4, 6, 9, 12, 16];

  @override
  List<CellPosition> getExtraCells(
    int row,
    int col,
    int boardSize, {
    dynamic extraData,
  }) {
    final cells = <CellPosition>[];

    // Main diagonal: row == col
    if (row == col) {
      for (int i = 0; i < boardSize; i++) {
        if (i != row) {
          cells.add(CellPosition(i, i));
        }
      }
    }

    // Anti-diagonal: row + col == boardSize - 1
    if (row + col == boardSize - 1) {
      for (int i = 0; i < boardSize; i++) {
        if (i != row) {
          cells.add(CellPosition(i, boardSize - 1 - i));
        }
      }
    }

    return cells;
  }

  @override
  String? getVisualStyle(int row, int col, int boardSize) {
    if (row == col || row + col == boardSize - 1) return 'diagonal';
    return null;
  }
}
