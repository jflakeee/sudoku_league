/// Tablet-Optimized Layout
///
/// Uses [LayoutBuilder] to switch between phone (vertical) and tablet
/// (side-by-side) layouts at a 600dp width breakpoint.
///
/// - Phone (< 600dp): Single column — grid on top, controls below.
/// - Tablet (>= 600dp): Two-panel — grid on the left, controls on the right.

import 'package:flutter/material.dart';

/// Width breakpoint for tablet layout (in logical pixels).
const double kTabletBreakpoint = 600.0;

/// Adaptive layout wrapper for the game screen.
///
/// Accepts the grid widget, a list of control widgets (numberpad, toolbar,
/// marking palette, etc.), and an optional header. Arranges them differently
/// based on available width.
///
/// ```dart
/// TabletLayout(
///   header: GameHeader(...),
///   grid: SudokuGrid(...),
///   controls: [ToolbarWidget(...), NumberpadWidget(...)],
/// )
/// ```
class TabletLayout extends StatelessWidget {
  /// Widget shown above the grid (game header with timer, score, etc.).
  final Widget? header;

  /// The Sudoku grid widget (always aspect ratio 1:1).
  final Widget grid;

  /// Control widgets rendered below (phone) or to the right (tablet).
  /// Typically: MarkingPalette, ToolbarWidget, NumberpadWidget.
  final List<Widget> controls;

  /// Optional overlay widgets placed on top of the grid (pause, game-over).
  final List<Widget> gridOverlays;

  const TabletLayout({
    super.key,
    this.header,
    required this.grid,
    this.controls = const [],
    this.gridOverlays = const [],
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= kTabletBreakpoint;

        if (isTablet) {
          return _buildTabletLayout(context, constraints);
        }
        return _buildPhoneLayout(context);
      },
    );
  }

  /// Phone layout: vertical column (header -> grid -> controls).
  Widget _buildPhoneLayout(BuildContext context) {
    return Column(
      children: [
        if (header != null) header!,
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: AspectRatio(
                aspectRatio: 1.0,
                child: Stack(
                  children: [
                    grid,
                    ...gridOverlays,
                  ],
                ),
              ),
            ),
          ),
        ),
        ...controls,
        const SizedBox(height: 8),
      ],
    );
  }

  /// Tablet layout: header on top, then a Row with grid left + controls right.
  Widget _buildTabletLayout(BuildContext context, BoxConstraints constraints) {
    // Calculate grid size: leave room for the side panel
    // Grid takes ~60% of width, controls take ~40%
    final availableHeight = constraints.maxHeight;
    final headerHeight = header != null ? 56.0 : 0.0;
    final gridMaxSize = availableHeight - headerHeight - 16;

    return Column(
      children: [
        if (header != null) header!,
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left: Sudoku Grid
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: gridMaxSize,
                    maxHeight: gridMaxSize,
                  ),
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: Stack(
                      children: [
                        grid,
                        ...gridOverlays,
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 24),

                // Right: Controls panel
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: controls,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
