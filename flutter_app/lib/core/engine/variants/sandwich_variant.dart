/// Sandwich Sudoku variant (P4-04)
///
/// Clues outside the grid indicate the sum of digits between
/// the 1 and 9 in that row/column.

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class SandwichVariant extends VariantRule {
  @override
  String get key => 'sandwich';

  @override
  String get label => '샌드위치';

  @override
  String get description => '1과 9 사이 숫자의 합 = 외부 숫자';

  @override
  List<int> get supportedSizes => const [9];

  @override
  bool get hasExtraData => true;

  @override
  List<CellPosition> getExtraCells(
    int row,
    int col,
    int boardSize, {
    dynamic extraData,
  }) {
    // Sandwich variant doesn't add extra cell constraints beyond standard.
    // The constraint is a sum constraint on the row/column,
    // which is validated differently (not by extra cells).
    return const [];
  }

  @override
  String? getVisualStyle(int row, int col, int boardSize) => null;
}
