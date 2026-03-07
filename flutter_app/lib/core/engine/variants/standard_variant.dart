/// Standard Sudoku variant — no extra constraints.
///
/// The default variant with only row/col/block rules.
/// Supports all board sizes (4, 6, 9, 12, 16).

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class StandardVariant extends VariantRule {
  @override
  String get key => 'standard';

  @override
  String get label => '기본';

  @override
  String get description => '표준 스도쿠 규칙';

  @override
  List<int> get supportedSizes => const [4, 6, 9, 12, 16];

  @override
  List<CellPosition> getExtraCells(
    int row,
    int col,
    int boardSize, {
    dynamic extraData,
  }) {
    return const [];
  }
}
