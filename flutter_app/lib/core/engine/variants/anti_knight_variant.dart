/// Anti-Knight Sudoku variant — chess knight move constraints.
///
/// No two cells that are a knight's move apart may contain the same digit.
/// Knight moves: L-shaped offsets (+-1, +-2) and (+-2, +-1).
/// 9x9 only.

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class AntiKnightVariant extends VariantRule {
  /// All eight knight-move offsets.
  static const List<List<int>> _offsets = [
    [-2, -1], [-2, 1],
    [-1, -2], [-1, 2],
    [1, -2],  [1, 2],
    [2, -1],  [2, 1],
  ];

  @override
  String get key => 'anti-knight';

  @override
  String get label => '안티나이트';

  @override
  String get description => '나이트 이동 위치에 같은 숫자 불가';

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
