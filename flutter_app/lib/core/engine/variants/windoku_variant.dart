/// Windoku (Hyper Sudoku) variant — four extra 3x3 window regions.
///
/// In addition to standard rules, four 3x3 windows must each contain
/// digits 1-9 without repetition:
///   - Window 1: rows 1-3, cols 1-3
///   - Window 2: rows 1-3, cols 5-7
///   - Window 3: rows 5-7, cols 1-3
///   - Window 4: rows 5-7, cols 5-7
/// (0-indexed, so rows/cols 1..3 means indices 1, 2, 3)
/// 9x9 only.

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class WindokuVariant extends VariantRule {
  /// The four windoku window regions (top-left corner of each 3x3 window).
  static const List<_Window> _windows = [
    _Window(rStart: 1, cStart: 1),
    _Window(rStart: 1, cStart: 5),
    _Window(rStart: 5, cStart: 1),
    _Window(rStart: 5, cStart: 5),
  ];

  @override
  String get key => 'windoku';

  @override
  String get label => '윈도쿠';

  @override
  String get description => '추가 4개 3x3 윈도우 영역에 1-9';

  @override
  List<int> get supportedSizes => const [9];

  @override
  List<CellPosition> getExtraCells(
    int row,
    int col,
    int boardSize, {
    dynamic extraData,
  }) {
    if (boardSize != 9) return const [];

    final cells = <CellPosition>[];

    for (final w in _windows) {
      if (row >= w.rStart &&
          row < w.rStart + 3 &&
          col >= w.cStart &&
          col < w.cStart + 3) {
        for (int r = w.rStart; r < w.rStart + 3; r++) {
          for (int c = w.cStart; c < w.cStart + 3; c++) {
            if (r != row || c != col) {
              cells.add(CellPosition(r, c));
            }
          }
        }
      }
    }

    return cells;
  }

  @override
  String? getVisualStyle(int row, int col, int boardSize) {
    if (boardSize != 9) return null;

    for (final w in _windows) {
      if (row >= w.rStart &&
          row < w.rStart + 3 &&
          col >= w.cStart &&
          col < w.cStart + 3) {
        return 'windoku-window';
      }
    }
    return null;
  }
}

/// Internal helper representing a windoku window's top-left corner.
class _Window {
  final int rStart;
  final int cStart;
  const _Window({required this.rStart, required this.cStart});
}
