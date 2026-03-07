import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/models/board.dart';
import 'package:sudoku_league/core/models/cell.dart';
import 'package:sudoku_league/core/models/game_state.dart';
import 'package:sudoku_league/core/theme/app_colors.dart';
import 'package:sudoku_league/core/theme/theme_constants.dart';
import 'package:sudoku_league/features/game/widgets/sudoku_grid.dart';

/// Wraps a widget with MaterialApp and theme containing AppColors.
Widget buildTestApp(Widget child) {
  return MaterialApp(
    theme: ThemeData(
      extensions: const [defaultLight],
    ),
    home: Scaffold(
      body: SizedBox(
        width: 400,
        height: 400,
        child: child,
      ),
    ),
  );
}

void main() {
  group('SudokuGrid Widget', () {
    late Board board;
    late GameState gameState;

    setUp(() {
      // Create a minimal 9x9 board with default values
      board = Board(boardSize: 9);
      gameState = const GameState();
    });

    testWidgets('renders a 9x9 grid of cells', (tester) async {
      await tester.pumpWidget(buildTestApp(
        SudokuGrid(
          board: board,
          gameState: gameState,
        ),
      ));

      // The grid should render 81 GestureDetector widgets (one per cell)
      // We check that the grid container exists
      expect(find.byType(SudokuGrid), findsOneWidget);
      // There should be 9 rows
      expect(find.byType(Row), findsWidgets);
    });

    testWidgets('calls onCellTap when a cell is tapped', (tester) async {
      int? tappedRow;
      int? tappedCol;

      await tester.pumpWidget(buildTestApp(
        SudokuGrid(
          board: board,
          gameState: gameState,
          onCellTap: (row, col) {
            tappedRow = row;
            tappedCol = col;
          },
        ),
      ));

      // Tap somewhere on the grid - the first cell area
      // The grid fills the 400x400 SizedBox, so each cell is ~44px
      // Tap the center of the first cell (roughly top-left area)
      await tester.tapAt(const Offset(20, 20));
      await tester.pump();

      expect(tappedRow, isNotNull);
      expect(tappedCol, isNotNull);
      expect(tappedRow, equals(0));
      expect(tappedCol, equals(0));
    });

    testWidgets('renders given cell values', (tester) async {
      // Create a board with a given value
      final cells = List.generate(9, (_) => List.filled(9, 0));
      cells[0][0] = 5;
      final given = List.generate(9, (_) => List.filled(9, false));
      given[0][0] = true;

      final boardWithValue = Board(
        boardSize: 9,
        cells: cells,
        given: given,
      );

      await tester.pumpWidget(buildTestApp(
        SudokuGrid(
          board: boardWithValue,
          gameState: gameState,
        ),
      ));

      // Should find the text '5' somewhere in the grid
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('does not render text for empty cells', (tester) async {
      // All cells are 0 (empty)
      await tester.pumpWidget(buildTestApp(
        SudokuGrid(
          board: board,
          gameState: gameState,
        ),
      ));

      // Should not find any digit text
      for (int i = 1; i <= 9; i++) {
        expect(find.text('$i'), findsNothing);
      }
    });

    testWidgets('renders without onCellTap (null callback)', (tester) async {
      await tester.pumpWidget(buildTestApp(
        SudokuGrid(
          board: board,
          gameState: gameState,
          onCellTap: null,
        ),
      ));

      // Should render without errors
      expect(find.byType(SudokuGrid), findsOneWidget);
    });
  });
}
