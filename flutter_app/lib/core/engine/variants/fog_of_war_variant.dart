/// Fog of War Sudoku variant (P4-05)
///
/// Only cells adjacent to solved cells are visible.
/// The rest are hidden behind fog.
/// Uses a visibilityMap to track which cells are revealed.

import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/models/cell.dart';

class FogOfWarVariant extends VariantRule {
  @override
  String get key => 'fog';

  @override
  String get label => '전장의 안개';

  @override
  String get description => '풀은 셀 주변만 공개됩니다';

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
    // Fog of War doesn't add extra cell constraints.
    // It only affects visibility, not validation.
    return const [];
  }

  @override
  String? getVisualStyle(int row, int col, int boardSize) => 'fog';

  /// Calculate visibility map based on solved cells.
  ///
  /// A cell is visible if:
  /// - It is a given (pre-filled) cell
  /// - It has been solved by the player
  /// - It is adjacent (including diagonally) to a visible cell
  static List<List<bool>> calculateVisibility(
    List<List<int>> board,
    List<List<bool>> given,
    int boardSize,
  ) {
    final visible = List.generate(
      boardSize,
      (_) => List<bool>.filled(boardSize, false),
    );

    // Mark given and filled cells as visible
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (given[r][c] || board[r][c] > 0) {
          visible[r][c] = true;
        }
      }
    }

    // Expand visibility to adjacent cells
    final expanded = List.generate(
      boardSize,
      (r) => List<bool>.from(visible[r]),
    );

    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (visible[r][c]) {
          for (int dr = -1; dr <= 1; dr++) {
            for (int dc = -1; dc <= 1; dc++) {
              final nr = r + dr;
              final nc = c + dc;
              if (nr >= 0 && nr < boardSize && nc >= 0 && nc < boardSize) {
                expanded[nr][nc] = true;
              }
            }
          }
        }
      }
    }

    return expanded;
  }
}
