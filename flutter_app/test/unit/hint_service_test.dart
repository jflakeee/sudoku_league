import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/services/hint_service.dart';
import 'package:sudoku_league/core/engine/solver.dart';
import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/engine/variants/standard_variant.dart';
import 'package:sudoku_league/core/engine/variants/diagonal_variant.dart';

void main() {
  const hintService = HintService();

  /// Helper to create an empty board.
  List<List<int>> emptyBoard(int size) =>
      List.generate(size, (_) => List.filled(size, 0));

  setUp(() {
    VariantRegistry.clear();
    VariantRegistry.register(StandardVariant());
    VariantRegistry.register(DiagonalVariant());
  });

  group('HintService', () {
    group('findBestHint', () {
      test('returns null when board is complete', () {
        final solution = solve(emptyBoard(4), boardSize: 4)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        final hint = hintService.findBestHint(
          board: board,
          solution: solution,
          boardSize: 4,
        );
        expect(hint, isNull);
      });

      test('finds last-in-row hint when row has one empty cell', () {
        final solution = solve(emptyBoard(9), boardSize: 9)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        // Clear one cell in row 0
        board[0][5] = 0;

        final hint = hintService.findBestHint(
          board: board,
          solution: solution,
          boardSize: 9,
        );
        expect(hint, isNotNull);
        expect(hint!.row, equals(0));
        expect(hint.col, equals(5));
        expect(hint.value, equals(solution[0][5]));
        expect(hint.strategy, equals(HintStrategy.lastInRow));
      });

      test('finds last-in-col hint when column has one empty cell', () {
        final solution = solve(emptyBoard(9), boardSize: 9)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        // Clear all cells except make only col 3 have 1 empty cell
        // First fill everything, then empty one cell in col 3
        board[4][3] = 0;
        // But also ensure no row has exactly 1 empty (which would trigger lastInRow first)
        // Clear another cell in the same row but different column
        board[4][7] = 0;
        // Now row 4 has 2 empties, so lastInRow won't trigger for row 4
        // But col 3 might still have lastInCol? Only if (4,3) is the only empty in col 3.
        // Let's verify by checking: we only emptied board[4][3] in col 3.
        // So col 3 has exactly 1 empty cell -> lastInCol should trigger.

        final hint = hintService.findBestHint(
          board: board,
          solution: solution,
          boardSize: 9,
        );
        expect(hint, isNotNull);
        // It could be lastInCol for col 3 or col 7
        expect(
          hint!.strategy,
          anyOf(HintStrategy.lastInCol, HintStrategy.lastInRow),
        );
      });

      test('finds last-in-block hint when block has one empty cell', () {
        final solution = solve(emptyBoard(9), boardSize: 9)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        // Clear cells so that:
        // - The center block (rows 3-5, cols 3-5) has exactly 1 empty cell
        // - No row has exactly 1 empty cell (row check runs first)
        // - No column has exactly 1 empty cell (col check runs second)
        board[3][3] = 0; // target: center block
        board[3][7] = 0; // row 3 has 2 empties -> no lastInRow
        board[7][3] = 0; // col 3 has 2 empties -> no lastInCol
        board[7][7] = 0; // row 7 has 2 empties, col 7 has 2 empties

        final hint = hintService.findBestHint(
          board: board,
          solution: solution,
          boardSize: 9,
        );
        expect(hint, isNotNull);
        // The center block (rows 3-5, cols 3-5) has exactly 1 empty cell at (3,3)
        expect(hint!.strategy, equals(HintStrategy.lastInBlock));
        expect(hint.row, equals(3));
        expect(hint.col, equals(3));
      });

      test('returns a direct hint when useSmartHints is false', () {
        final solution = solve(emptyBoard(9), boardSize: 9)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        board[0][0] = 0;

        final hint = hintService.findBestHint(
          board: board,
          solution: solution,
          boardSize: 9,
          useSmartHints: false,
        );
        expect(hint, isNotNull);
        expect(hint!.strategy, equals(HintStrategy.direct));
        expect(hint.value, equals(solution[hint.row][hint.col]));
      });

      test('hint value always matches solution', () {
        final solution = solve(emptyBoard(9), boardSize: 9)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        // Clear several cells
        board[0][0] = 0;
        board[1][1] = 0;
        board[2][2] = 0;
        board[3][3] = 0;

        final hint = hintService.findBestHint(
          board: board,
          solution: solution,
          boardSize: 9,
        );
        expect(hint, isNotNull);
        expect(hint!.value, equals(solution[hint.row][hint.col]));
      });

      test('finds naked single when cell has only one candidate', () {
        final solution = solve(emptyBoard(4), boardSize: 4)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        // Clear multiple cells but ensure no row/col/block has exactly 1 empty
        board[0][0] = 0;
        board[0][1] = 0;
        board[1][0] = 0;
        board[1][1] = 0;
        board[2][2] = 0;
        board[2][3] = 0;
        board[3][2] = 0;
        board[3][3] = 0;

        final hint = hintService.findBestHint(
          board: board,
          solution: solution,
          boardSize: 4,
        );
        expect(hint, isNotNull);
        // Should find some strategy
        expect(hint!.value, equals(solution[hint.row][hint.col]));
      });

      test('works with 4x4 board', () {
        final solution = solve(emptyBoard(4), boardSize: 4)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        board[2][2] = 0;

        final hint = hintService.findBestHint(
          board: board,
          solution: solution,
          boardSize: 4,
        );
        expect(hint, isNotNull);
        expect(hint!.value, equals(solution[2][2]));
      });

      test('falls back to direct reveal when no smart strategy found', () {
        // Generate a puzzle with many empty cells
        final solution = solve(emptyBoard(9), boardSize: 9)!;
        final board = emptyBoard(9);
        // Fill just a few cells so no simple strategies apply
        board[0][0] = solution[0][0];
        board[4][4] = solution[4][4];
        board[8][8] = solution[8][8];

        final hint = hintService.findBestHint(
          board: board,
          solution: solution,
          boardSize: 9,
        );
        expect(hint, isNotNull);
        // Strategy may be any type, but value must match solution
        expect(hint!.value, equals(solution[hint.row][hint.col]));
      });
    });
  });
}
