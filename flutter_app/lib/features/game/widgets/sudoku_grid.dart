import 'package:flutter/material.dart';

import '../../../core/models/board.dart';
import '../../../core/models/cage.dart';
import '../../../core/models/cell.dart';
import '../../../core/models/game_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/cell_animations.dart';
import 'sudoku_cell.dart';

/// Main Sudoku grid widget.
///
/// Renders a [boardSize] x [boardSize] grid of [SudokuCell] widgets with
/// block-boundary thick borders, highlight logic, and variant-specific
/// visual elements (diagonal background, windoku regions, even-odd markers,
/// killer cage borders + sums).
///
/// This is a pure UI component — all game logic is handled via callbacks.
class SudokuGrid extends StatelessWidget {
  /// The current board data.
  final Board board;

  /// The current UI game state (selection, conflicts, etc.).
  final GameState gameState;

  /// Called when the player taps a cell.
  final void Function(int row, int col)? onCellTap;

  /// Whether the game is complete (triggers cell wave animation).
  final bool isComplete;

  const SudokuGrid({
    super.key,
    required this.board,
    required this.gameState,
    this.onCellTap,
    this.isComplete = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final gridSize = board.boardSize;
    final blockRows = board.blockSize.rows;
    final blockCols = board.blockSize.cols;

    // Pre-compute cage lookup for killer variant
    final cageLookup = _buildCageLookup(board.cages, gridSize);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Use the smallest dimension to keep the grid square
        final availableSize =
            constraints.maxWidth < constraints.maxHeight
                ? constraints.maxWidth
                : constraints.maxHeight;

        // Account for outer border
        const outerBorderWidth = 2.0;
        final innerSize = availableSize - outerBorderWidth * 2;
        final cellSize = innerSize / gridSize;

        return Container(
          width: availableSize,
          height: availableSize,
          decoration: BoxDecoration(
            border: Border.all(
              color: colors.gridLineBold,
              width: outerBorderWidth,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Column(
              children: List.generate(gridSize, (row) {
                return Expanded(
                  child: Row(
                    children: List.generate(gridSize, (col) {
                      final cellValue = board.cells[row][col];
                      final isGiven = board.given[row][col];

                      // Build the base cell widget
                      Widget cellWidget = SudokuCell(
                        value: cellValue,
                        notes: board.notes.get(row, col),
                        boardSize: gridSize,
                        blockRows: blockRows,
                        blockCols: blockCols,
                        displayState: _buildCellDisplayState(
                          row,
                          col,
                          gridSize,
                          blockRows,
                          blockCols,
                          cageLookup,
                        ),
                        cellSize: cellSize,
                        onTap: onCellTap != null
                            ? () => onCellTap!(row, col)
                            : null,
                      );

                      // Wrap with InputBounce for non-given cells that have a value
                      if (!isGiven && cellValue != 0) {
                        cellWidget = InputBounce(
                          trigger: cellValue,
                          child: cellWidget,
                        );
                      }

                      // Wrap with CellWave for completion animation
                      if (isComplete) {
                        cellWidget = CellWave(
                          animate: true,
                          delay: Duration(
                            milliseconds: (row * gridSize + col) * 20,
                          ),
                          child: cellWidget,
                        );
                      }

                      return Expanded(
                        child: Container(
                          decoration: _buildCellBorder(
                            row,
                            col,
                            gridSize,
                            blockRows,
                            blockCols,
                            colors,
                          ),
                          child: cellWidget,
                        ),
                      );
                    }),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }

  /// Build border decoration for a single cell (grid lines + block boundaries).
  BoxDecoration _buildCellBorder(
    int row,
    int col,
    int gridSize,
    int blockRows,
    int blockCols,
    AppColors colors,
  ) {
    const thinWidth = 0.5;
    const thickWidth = 1.5;

    final isBlockRight =
        col < gridSize - 1 && (col + 1) % blockCols == 0;
    final isBlockBottom =
        row < gridSize - 1 && (row + 1) % blockRows == 0;
    final isLastCol = col == gridSize - 1;
    final isLastRow = row == gridSize - 1;

    return BoxDecoration(
      border: Border(
        right: isLastCol
            ? BorderSide.none
            : BorderSide(
                color: isBlockRight ? colors.gridLineBold : colors.gridLine,
                width: isBlockRight ? thickWidth : thinWidth,
              ),
        bottom: isLastRow
            ? BorderSide.none
            : BorderSide(
                color: isBlockBottom ? colors.gridLineBold : colors.gridLine,
                width: isBlockBottom ? thickWidth : thinWidth,
              ),
      ),
    );
  }

  /// Build display state for a single cell, including highlight logic
  /// and variant-specific visual flags.
  CellDisplayState _buildCellDisplayState(
    int row,
    int col,
    int gridSize,
    int blockRows,
    int blockCols,
    Map<int, _CageCellInfo> cageLookup,
  ) {
    final value = board.cells[row][col];
    final isGiven = board.given[row][col];
    final selected = gameState.selectedCell;

    // Selection and highlight flags
    bool isSelected = false;
    bool isHighlighted = false;
    bool isSameNumber = false;

    if (selected != null) {
      final sr = selected.row;
      final sc = selected.col;

      isSelected = row == sr && col == sc;

      if (!isSelected) {
        // Same row, column, or block
        isHighlighted = row == sr ||
            col == sc ||
            _isSameBlock(row, col, sr, sc, blockRows, blockCols);

        // Variant-specific extra highlighting
        if (!isHighlighted) {
          isHighlighted = _isVariantRelated(
            row, col, sr, sc, gridSize, board.variant,
          );
        }
      }

      // Same number highlighting
      final selectedValue = board.cells[sr][sc];
      if (selectedValue != 0 && value == selectedValue) {
        isSameNumber = true;
      }
    }

    // Also highlight via highlightedNumber (from gameState)
    if (gameState.highlightedNumber != null &&
        gameState.highlightedNumber != 0 &&
        value == gameState.highlightedNumber) {
      isSameNumber = true;
    }

    // Error: value does not match solution
    final isError = !isGiven &&
        value != 0 &&
        board.solution[row][col] != 0 &&
        value != board.solution[row][col];

    // Conflict check
    final isConflict = gameState.conflicts
        .any((pos) => pos.row == row && pos.col == col);

    // Marking color
    final markingColorIndex = board.getCellColor(row, col);

    // Even/Odd
    final evenOdd = board.evenOddMap != null
        ? board.evenOddMap![row][col]
        : 0;

    // Diagonal variant
    final isDiagonal = board.variant == 'diagonal' &&
        (row == col || row + col == gridSize - 1);

    // Windoku variant
    final isWindoku = board.variant == 'windoku' &&
        _isWindokuRegion(row, col);

    // Cage borders (killer variant)
    final cageInfo = cageLookup[row * gridSize + col];

    return CellDisplayState(
      isGiven: isGiven,
      isSelected: isSelected,
      isHighlighted: isHighlighted,
      isSameNumber: isSameNumber,
      isError: isError,
      isConflict: isConflict,
      markingColorIndex: markingColorIndex,
      evenOdd: evenOdd,
      isDiagonal: isDiagonal,
      isWindoku: isWindoku,
      cageBorderTop: cageInfo?.borderTop ?? false,
      cageBorderBottom: cageInfo?.borderBottom ?? false,
      cageBorderLeft: cageInfo?.borderLeft ?? false,
      cageBorderRight: cageInfo?.borderRight ?? false,
      cageSum: cageInfo?.sum,
    );
  }

  /// Check if two cells are in the same block.
  static bool _isSameBlock(
    int r1, int c1, int r2, int c2, int blockRows, int blockCols,
  ) {
    return (r1 ~/ blockRows == r2 ~/ blockRows) &&
        (c1 ~/ blockCols == c2 ~/ blockCols);
  }

  /// Check if a cell is related to the selected cell via variant rules.
  static bool _isVariantRelated(
    int row, int col, int selRow, int selCol, int gridSize, String variant,
  ) {
    switch (variant) {
      case 'diagonal':
        // Both on main diagonal
        if (row == col && selRow == selCol) return true;
        // Both on anti-diagonal
        if (row + col == gridSize - 1 &&
            selRow + selCol == gridSize - 1) return true;
        return false;

      case 'anti-knight':
        final dr = (row - selRow).abs();
        final dc = (col - selCol).abs();
        return (dr == 1 && dc == 2) || (dr == 2 && dc == 1);

      case 'anti-king':
        final dr = (row - selRow).abs();
        final dc = (col - selCol).abs();
        return dr <= 1 && dc <= 1 && (dr + dc > 0);

      case 'windoku':
        // Check if both cells are in the same windoku region
        final region1 = _getWindokuRegion(row, col);
        final region2 = _getWindokuRegion(selRow, selCol);
        return region1 != null && region1 == region2;

      default:
        return false;
    }
  }

  /// Check if a cell is in a windoku shaded region.
  /// Windoku has 4 extra 3x3 regions at rows/cols 1-3, 5-7.
  static bool _isWindokuRegion(int row, int col) {
    return _getWindokuRegion(row, col) != null;
  }

  /// Get the windoku region index (0-3) for a cell, or null if not in one.
  static int? _getWindokuRegion(int row, int col) {
    final rowGroup = _windokuGroup(row);
    final colGroup = _windokuGroup(col);
    if (rowGroup < 0 || colGroup < 0) return null;
    return rowGroup * 2 + colGroup;
  }

  /// Map row/col to windoku group index (0 or 1), or -1 if not in a group.
  static int _windokuGroup(int index) {
    if (index >= 1 && index <= 3) return 0;
    if (index >= 5 && index <= 7) return 1;
    return -1;
  }

  /// Pre-compute killer cage lookup: position key -> cage cell info.
  static Map<int, _CageCellInfo> _buildCageLookup(
    List<Cage>? cages,
    int gridSize,
  ) {
    final lookup = <int, _CageCellInfo>{};
    if (cages == null || cages.isEmpty) return lookup;

    for (final cage in cages) {
      final cellSet = <int>{};
      for (final pos in cage.cells) {
        cellSet.add(pos.row * gridSize + pos.col);
      }

      // Sort cells to find top-left for sum label
      final sorted = [...cage.cells]
        ..sort((a, b) {
          final rowCmp = a.row.compareTo(b.row);
          return rowCmp != 0 ? rowCmp : a.col.compareTo(b.col);
        });
      final firstKey = sorted[0].row * gridSize + sorted[0].col;

      for (final pos in cage.cells) {
        final key = pos.row * gridSize + pos.col;
        lookup[key] = _CageCellInfo(
          borderTop:
              !cellSet.contains((pos.row - 1) * gridSize + pos.col),
          borderBottom:
              !cellSet.contains((pos.row + 1) * gridSize + pos.col),
          borderLeft:
              !cellSet.contains(pos.row * gridSize + (pos.col - 1)),
          borderRight:
              !cellSet.contains(pos.row * gridSize + (pos.col + 1)),
          sum: key == firstKey ? cage.sum : null,
        );
      }
    }

    return lookup;
  }
}

/// Internal helper for killer cage cell border/sum info.
class _CageCellInfo {
  final bool borderTop;
  final bool borderBottom;
  final bool borderLeft;
  final bool borderRight;
  final int? sum;

  const _CageCellInfo({
    required this.borderTop,
    required this.borderBottom,
    required this.borderLeft,
    required this.borderRight,
    this.sum,
  });
}
