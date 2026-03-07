import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Visual state flags for a single Sudoku cell.
///
/// Multiple flags can be active simultaneously (e.g. a cell can be both
/// [isHighlighted] and [isSameNumber]).
class CellDisplayState {
  /// Whether the cell value was pre-filled by the puzzle generator.
  final bool isGiven;

  /// Whether this cell is the currently selected cell.
  final bool isSelected;

  /// Whether this cell shares the same row/col/block as the selected cell.
  final bool isHighlighted;

  /// Whether this cell contains the same non-zero digit as the selected cell.
  final bool isSameNumber;

  /// Whether this cell has an incorrect value (error).
  final bool isError;

  /// Whether this cell is in the current conflict set.
  final bool isConflict;

  /// Marking color index (0 = none, 1-6 = color).
  final int markingColorIndex;

  /// Even/Odd constraint (0 = none, 1 = odd, 2 = even).
  final int evenOdd;

  /// Whether this cell is on a diagonal (for diagonal variant background).
  final bool isDiagonal;

  /// Whether this cell is in a windoku region.
  final bool isWindoku;

  /// Cage border flags (for killer variant).
  final bool cageBorderTop;
  final bool cageBorderBottom;
  final bool cageBorderLeft;
  final bool cageBorderRight;

  /// Cage sum label (shown in top-left of the first cell in a cage).
  final int? cageSum;

  const CellDisplayState({
    this.isGiven = false,
    this.isSelected = false,
    this.isHighlighted = false,
    this.isSameNumber = false,
    this.isError = false,
    this.isConflict = false,
    this.markingColorIndex = 0,
    this.evenOdd = 0,
    this.isDiagonal = false,
    this.isWindoku = false,
    this.cageBorderTop = false,
    this.cageBorderBottom = false,
    this.cageBorderLeft = false,
    this.cageBorderRight = false,
    this.cageSum,
  });
}

/// Marking color palette (translucent tints for cell background).
const List<Color> _kMarkingColors = [
  Color(0x00000000), // 0: none
  Color(0x59FFEB3B), // 1: yellow
  Color(0x594CAF50), // 2: green
  Color(0x592196F3), // 3: blue
  Color(0x59FF9800), // 4: orange
  Color(0x599C27B0), // 5: purple
  Color(0x59F44336), // 6: red
];

/// Individual Sudoku cell widget.
///
/// Renders a single cell with its value or pencil-mark notes, applying
/// background colors based on [displayState]. Uses [AnimatedContainer]
/// for smooth background transitions.
class SudokuCell extends StatelessWidget {
  /// Cell value (0 = empty, 1..N = digit).
  final int value;

  /// Pencil-mark notes (sorted list of candidate digits).
  final List<int> notes;

  /// Board dimension (determines notes mini-grid layout).
  final int boardSize;

  /// Number of block rows (for notes mini-grid).
  final int blockRows;

  /// Number of block columns (for notes mini-grid).
  final int blockCols;

  /// Visual state flags.
  final CellDisplayState displayState;

  /// Cell size in logical pixels.
  final double cellSize;

  /// Tap callback.
  final VoidCallback? onTap;

  const SudokuCell({
    super.key,
    required this.value,
    required this.notes,
    required this.boardSize,
    required this.blockRows,
    required this.blockCols,
    required this.displayState,
    required this.cellSize,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    final bgColor = _resolveBackgroundColor(colors);
    final textColor = _resolveTextColor(colors);
    final fontSize = _resolveFontSize();

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: bgColor,
          border: _buildCageBorder(colors),
        ),
        child: Stack(
          children: [
            // Even/Odd marker (background circle)
            if (displayState.evenOdd != 0)
              Positioned.fill(
                child: Center(
                  child: Container(
                    width: cellSize * 0.75,
                    height: cellSize * 0.75,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: displayState.evenOdd == 2
                          ? const Color(0x1A9E9E9E) // even: light gray
                          : const Color(0x1A424242), // odd: darker gray
                    ),
                  ),
                ),
              ),

            // Cage sum label (top-left corner)
            if (displayState.cageSum != null)
              Positioned(
                top: 1,
                left: 2,
                child: Text(
                  '${displayState.cageSum}',
                  style: TextStyle(
                    fontSize: cellSize * 0.22,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                    height: 1.0,
                  ),
                ),
              ),

            // Main content: value or notes
            Positioned.fill(
              child: value != 0
                  ? _buildValueWidget(textColor, fontSize)
                  : notes.isNotEmpty
                      ? _buildNotesWidget(colors)
                      : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  /// Build the main digit display.
  Widget _buildValueWidget(Color textColor, double fontSize) {
    return Center(
      child: Text(
        _digitToString(value),
        style: TextStyle(
          fontSize: fontSize,
          fontWeight:
              displayState.isGiven ? FontWeight.w700 : FontWeight.w500,
          color: textColor,
          height: 1.0,
        ),
      ),
    );
  }

  /// Build the pencil-mark notes mini-grid.
  Widget _buildNotesWidget(AppColors colors) {
    // For boardSize <= 9, use a 3x3 grid
    // For boardSize > 9, use blockCols x blockRows grid
    final gridCols = boardSize <= 9 ? 3 : blockCols;
    final gridRows = boardSize <= 9 ? 3 : blockRows;
    final notesFontSize = cellSize * (boardSize <= 9 ? 0.26 : 0.18);

    final noteSet = notes.toSet();

    return Padding(
      padding: EdgeInsets.all(cellSize * 0.04),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridCols,
        ),
        itemCount: gridRows * gridCols,
        itemBuilder: (context, index) {
          final n = index + 1;
          if (n > boardSize) return const SizedBox.shrink();

          return Center(
            child: Text(
              noteSet.contains(n) ? _digitToString(n) : '',
              style: TextStyle(
                fontSize: notesFontSize,
                fontWeight: FontWeight.w400,
                color: colors.noteText,
                height: 1.0,
              ),
            ),
          );
        },
      ),
    );
  }

  /// Resolve the cell background color based on display state priority.
  Color _resolveBackgroundColor(AppColors colors) {
    // Marking color takes lowest visual priority (background tint)
    Color base = Colors.transparent;

    if (displayState.markingColorIndex > 0 &&
        displayState.markingColorIndex < _kMarkingColors.length) {
      base = _kMarkingColors[displayState.markingColorIndex];
    }

    // Variant backgrounds
    if (displayState.isDiagonal) {
      base = Color.alphaBlend(
        colors.primary.withOpacity(0.06),
        base == Colors.transparent ? colors.surface : base,
      );
    }
    if (displayState.isWindoku) {
      base = Color.alphaBlend(
        colors.primary.withOpacity(0.08),
        base == Colors.transparent ? colors.surface : base,
      );
    }

    // Highlight layers (increasing priority)
    if (displayState.isHighlighted) {
      return Color.alphaBlend(colors.cellHighlight, base);
    }
    if (displayState.isSameNumber) {
      return Color.alphaBlend(colors.cellSameNumber, base);
    }
    if (displayState.isSelected) {
      return colors.cellSelected;
    }
    if (displayState.isConflict || displayState.isError) {
      return colors.cellError.withOpacity(0.15);
    }

    return base == Colors.transparent ? colors.surface : base;
  }

  /// Resolve the text color for the cell digit.
  Color _resolveTextColor(AppColors colors) {
    if (displayState.isError || displayState.isConflict) {
      return colors.cellError;
    }
    if (displayState.isGiven) {
      return colors.cellGiven;
    }
    return colors.textInput;
  }

  /// Resolve the font size for the cell digit.
  double _resolveFontSize() {
    if (boardSize <= 6) return cellSize * 0.5;
    if (boardSize <= 9) return cellSize * 0.45;
    if (boardSize <= 12) return cellSize * 0.38;
    return cellSize * 0.32; // 16x16
  }

  /// Build cage dashed border for killer variant.
  Border? _buildCageBorder(AppColors colors) {
    final ds = displayState;
    if (!ds.cageBorderTop &&
        !ds.cageBorderBottom &&
        !ds.cageBorderLeft &&
        !ds.cageBorderRight) {
      return null;
    }

    const cageWidth = 1.5;
    final cageColor = colors.textSecondary.withOpacity(0.5);

    return Border(
      top: ds.cageBorderTop
          ? BorderSide(color: cageColor, width: cageWidth)
          : BorderSide.none,
      bottom: ds.cageBorderBottom
          ? BorderSide(color: cageColor, width: cageWidth)
          : BorderSide.none,
      left: ds.cageBorderLeft
          ? BorderSide(color: cageColor, width: cageWidth)
          : BorderSide.none,
      right: ds.cageBorderRight
          ? BorderSide(color: cageColor, width: cageWidth)
          : BorderSide.none,
    );
  }

  /// Convert digit to display string (A-G for 10-16).
  static String _digitToString(int digit) {
    if (digit <= 0) return '';
    if (digit <= 9) return '$digit';
    // For 12x12 and 16x16, use hex-like labels
    return String.fromCharCode('A'.codeUnitAt(0) + digit - 10);
  }
}
