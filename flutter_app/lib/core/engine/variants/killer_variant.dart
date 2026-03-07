/// Killer Sudoku variant — cage sum and uniqueness constraints.
///
/// Cells within a cage must:
///   1. Sum to the cage's target sum
///   2. Not contain duplicate digits
///
/// Extra data: a list of [Cage] objects (from `core/models/cage.dart`).
/// getExtraCells returns the other cells in the same cage, enforcing
/// the uniqueness constraint through the standard duplicate-checking path.
/// Sum validation must be handled separately by the validator.
/// 9x9 only.

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cage.dart';
import 'package:sudoku_league/core/models/cell.dart';

class KillerVariant extends VariantRule {
  @override
  String get key => 'killer';

  @override
  String get label => '킬러';

  @override
  String get description => '점선 영역의 합이 표시된 숫자와 같아야 함';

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
    if (extraData == null) return const [];

    final List<Cage> cages;
    if (extraData is List<Cage>) {
      cages = extraData;
    } else if (extraData is Map && extraData.containsKey('cages')) {
      final raw = extraData['cages'];
      if (raw is List<Cage>) {
        cages = raw;
      } else if (raw is List) {
        cages = raw
            .map((c) => c is Cage
                ? c
                : Cage.fromJson(c as Map<String, dynamic>))
            .toList();
      } else {
        return const [];
      }
    } else {
      return const [];
    }

    for (final cage in cages) {
      final inCage = cage.cells.any((c) => c.row == row && c.col == col);
      if (inCage) {
        return cage.cells
            .where((c) => c.row != row || c.col != col)
            .toList();
      }
    }

    return const [];
  }

  /// Validates whether a completed cage's values sum to the target.
  ///
  /// Returns true if valid (sum matches and no duplicates),
  /// false if the cage is complete but invalid.
  /// Returns null if the cage is not yet fully filled.
  static bool? validateCageSum(Cage cage, List<List<int>> board) {
    final values = <int>[];
    for (final cell in cage.cells) {
      final v = board[cell.row][cell.col];
      if (v == 0) return null; // Not yet complete
      values.add(v);
    }

    // Check for duplicates
    if (values.toSet().length != values.length) return false;

    // Check sum
    final actualSum = values.fold<int>(0, (a, b) => a + b);
    return actualSum == cage.sum;
  }
}
