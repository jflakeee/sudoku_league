/// Thermo Sudoku variant (P4-02)
///
/// Numbers along a thermometer path must increase from bulb to tip.
/// Thermometer paths are stored as extra data.

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class ThermoVariant extends VariantRule {
  @override
  String get key => 'thermo';

  @override
  String get label => '서모';

  @override
  String get description => '온도계 경로를 따라 숫자가 증가해야 합니다';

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

    // extraData: List of thermo paths
    // Each path: List<{row, col}>
    final thermos = extraData as List<dynamic>;
    final result = <CellPosition>[];

    for (final thermo in thermos) {
      final path = thermo as List<dynamic>;
      bool found = false;
      for (final cell in path) {
        final cr = cell as Map<String, dynamic>;
        final r = cr['row'] as int;
        final c = cr['col'] as int;
        if (r == row && c == col) {
          found = true;
          break;
        }
      }
      if (found) {
        for (final cell in path) {
          final cr = cell as Map<String, dynamic>;
          final r = cr['row'] as int;
          final c = cr['col'] as int;
          if (r != row || c != col) {
            result.add(CellPosition(r, c));
          }
        }
      }
    }

    return result;
  }

  @override
  String? getVisualStyle(int row, int col, int boardSize) => null;
}
