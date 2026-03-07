/// Anti-King Sudoku variant — chess king diagonal move constraints.
///
/// No two diagonally adjacent cells may contain the same digit.
/// Only diagonal adjacency (not orthogonal, which is already covered
/// by standard row/column rules).
/// 9x9 only.

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class AntiKingVariant extends VariantRule {
  /// Four diagonal-adjacent offsets (king's diagonal moves only).
  static const List<List<int>> _offsets = [
    [-1, -1], [-1, 1],
    [1, -1],  [1, 1],
  ];

  @override
  String get key => 'anti-king';

  @override
  String get label => '안티킹';

  @override
  String get description => '대각선 인접 셀에 같은 숫자 불가';

  @override
  List<int> get supportedSizes => const [9];

  @override
  List<CellPosition> getExtraCells(
    int row,
    int col,
    int boardSize, {
    dynamic extraData,
  }) {
    return _offsets
        .map((o) => CellPosition(row + o[0], col + o[1]))
        .where((c) =>
            c.row >= 0 &&
            c.row < boardSize &&
            c.col >= 0 &&
            c.col < boardSize)
        .toList();
  }
}
