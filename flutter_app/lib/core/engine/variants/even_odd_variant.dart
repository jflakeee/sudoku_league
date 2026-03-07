/// Even-Odd Sudoku variant — parity constraints on marked cells.
///
/// Certain cells are marked as "even" or "odd", restricting which
/// digits can be placed there. No extra cell-to-cell constraints
/// (getExtraCells returns empty), but the variant requires an
/// evenOddMap as extra data for validation.
/// 9x9 only.

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class EvenOddVariant extends VariantRule {
  @override
  String get key => 'even-odd';

  @override
  String get label => '짝홀';

  @override
  String get description => '표시된 셀은 짝수 또는 홀수만 가능';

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
    // Even-odd has no extra cell-to-cell constraints.
    // Parity validation is handled separately by the validator
    // using the evenOddMap data.
    return const [];
  }

  /// Validates whether [value] satisfies the even/odd constraint
  /// at ([row], [col]) given the [evenOddMap].
  ///
  /// [evenOddMap] is a 2D list (or Map) where:
  ///   - 0 = no constraint
  ///   - 1 = odd only
  ///   - 2 = even only
  ///
  /// Returns true if the value is allowed, false if it violates
  /// the parity constraint.
  static bool isValueAllowed(
    int value,
    int row,
    int col,
    List<List<int>> evenOddMap,
  ) {
    if (value == 0) return true;
    if (row < 0 ||
        row >= evenOddMap.length ||
        col < 0 ||
        col >= evenOddMap[row].length) {
      return true;
    }

    final constraint = evenOddMap[row][col];
    if (constraint == 0) return true; // No constraint
    if (constraint == 1) return value.isOdd; // Odd only
    if (constraint == 2) return value.isEven; // Even only
    return true;
  }
}
