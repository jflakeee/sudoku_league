/// Arrow Sudoku variant (P4-03)
///
/// A circle cell contains a digit equal to the sum of digits
/// along its arrow shaft.

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class ArrowVariant extends VariantRule {
  @override
  String get key => 'arrow';

  @override
  String get label => '화살표';

  @override
  String get description => '화살표 선 위 숫자의 합 = 원 숫자';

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

    // extraData: List of arrows
    // Each arrow: { circle: {row, col}, shaft: [{row, col}, ...] }
    final arrows = extraData as List<dynamic>;
    final result = <CellPosition>[];

    for (final arrow in arrows) {
      final a = arrow as Map<String, dynamic>;
      final circle = a['circle'] as Map<String, dynamic>;
      final shaft = a['shaft'] as List<dynamic>;

      final cr = circle['row'] as int;
      final cc = circle['col'] as int;

      // Check if this cell is the circle or on the shaft
      bool isInArrow = (cr == row && cc == col);
      if (!isInArrow) {
        for (final s in shaft) {
          final sc = s as Map<String, dynamic>;
          if (sc['row'] == row && sc['col'] == col) {
            isInArrow = true;
            break;
          }
        }
      }

      if (isInArrow) {
        // Add circle if not self
        if (cr != row || cc != col) {
          result.add(CellPosition(cr, cc));
        }
        // Add shaft cells if not self
        for (final s in shaft) {
          final sc = s as Map<String, dynamic>;
          final sr = sc['row'] as int;
          final scc = sc['col'] as int;
          if (sr != row || scc != col) {
            result.add(CellPosition(sr, scc));
          }
        }
      }
    }

    return result;
  }

  @override
  String? getVisualStyle(int row, int col, int boardSize) => null;
}
