import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/engine/validator.dart';
import 'package:sudoku_league/core/engine/solver.dart';
import 'package:sudoku_league/core/models/cell.dart';

void main() {
  /// Helper to create an empty board.
  List<List<int>> emptyBoard(int size) =>
      List.generate(size, (_) => List.filled(size, 0));

  group('Validator', () {
    group('validateMove', () {
      test('returns valid=true when matching solution', () {
        final board = emptyBoard(4);
        final solution = solve(emptyBoard(4), boardSize: 4)!;
        final val = solution[0][0];

        final result =
            validateMove(board, solution, 0, 0, val, boardSize: 4);
        expect(result.valid, isTrue);
      });

      test('returns valid=false when not matching solution', () {
        final solution = solve(emptyBoard(4), boardSize: 4)!;
        final board = emptyBoard(4);
        // Pick a wrong value
        final wrong = solution[0][0] == 1 ? 2 : 1;

        final result =
            validateMove(board, solution, 0, 0, wrong, boardSize: 4);
        expect(result.valid, isFalse);
      });

      test('returns complete=true when board fully matches solution', () {
        final solution = solve(emptyBoard(4), boardSize: 4)!;
        // Fill all but one cell
        final board = solution.map((r) => List<int>.from(r)).toList();
        final lastVal = board[3][3];
        board[3][3] = 0;

        final result =
            validateMove(board, solution, 3, 3, lastVal, boardSize: 4);
        expect(result.valid, isTrue);
        expect(result.complete, isTrue);
      });

      test('returns complete=false when board is not fully filled', () {
        final solution = solve(emptyBoard(4), boardSize: 4)!;
        final board = emptyBoard(4);
        final val = solution[0][0];

        final result =
            validateMove(board, solution, 0, 0, val, boardSize: 4);
        expect(result.valid, isTrue);
        expect(result.complete, isFalse);
      });
    });

    group('checkConflicts', () {
      test('detects row conflict', () {
        final board = emptyBoard(9);
        board[0][5] = 7;
        final conflicts = checkConflicts(board, 0, 0, 7, boardSize: 9);
        expect(conflicts, contains(const CellPosition(0, 5)));
      });

      test('detects column conflict', () {
        final board = emptyBoard(9);
        board[5][0] = 3;
        final conflicts = checkConflicts(board, 0, 0, 3, boardSize: 9);
        expect(conflicts, contains(const CellPosition(5, 0)));
      });

      test('detects block conflict', () {
        final board = emptyBoard(9);
        board[1][1] = 4;
        final conflicts = checkConflicts(board, 0, 0, 4, boardSize: 9);
        expect(conflicts, contains(const CellPosition(1, 1)));
      });

      test('returns empty list when no conflicts', () {
        final board = emptyBoard(9);
        final conflicts = checkConflicts(board, 0, 0, 1, boardSize: 9);
        expect(conflicts, isEmpty);
      });

      test('does not include the target cell itself', () {
        final board = emptyBoard(9);
        board[0][0] = 5;
        final conflicts = checkConflicts(board, 0, 0, 5, boardSize: 9);
        expect(
          conflicts.any((c) => c.row == 0 && c.col == 0),
          isFalse,
        );
      });

      test('detects multiple conflicts simultaneously', () {
        final board = emptyBoard(9);
        board[0][3] = 2; // row conflict
        board[4][0] = 2; // column conflict
        board[1][1] = 2; // block conflict
        final conflicts = checkConflicts(board, 0, 0, 2, boardSize: 9);
        expect(conflicts.length, equals(3));
      });

      test('does not report conflict for out-of-range number', () {
        final board = emptyBoard(9);
        board[0][1] = 5;
        final conflicts = checkConflicts(board, 0, 0, 0, boardSize: 9);
        expect(conflicts, isEmpty);
      });

      test('works with variant getExtraCells', () {
        final board = emptyBoard(9);
        board[8][8] = 1; // anti-diagonal partner of (0,0) on 9x9

        // Provide diagonal extra cells
        List<CellPosition> diagonalExtra(
            String variant, int row, int col, int boardSize) {
          if (row == col) {
            return [
              for (int i = 0; i < boardSize; i++)
                if (i != row) CellPosition(i, i)
            ];
          }
          if (row + col == boardSize - 1) {
            return [
              for (int i = 0; i < boardSize; i++)
                if (i != row) CellPosition(i, boardSize - 1 - i)
            ];
          }
          return [];
        }

        final conflicts = checkConflicts(
          board, 0, 0, 1,
          boardSize: 9,
          variant: 'diagonal',
          getExtraCells: diagonalExtra,
        );
        // (8,8) is on the main diagonal along with (0,0)
        expect(conflicts, contains(const CellPosition(8, 8)));
      });
    });

    group('isBoardComplete', () {
      test('returns true when board matches solution', () {
        final solution = solve(emptyBoard(4), boardSize: 4)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        expect(isBoardComplete(board, solution, boardSize: 4), isTrue);
      });

      test('returns false when a cell differs from solution', () {
        final solution = solve(emptyBoard(4), boardSize: 4)!;
        final board = solution.map((r) => List<int>.from(r)).toList();
        board[0][0] = 0;
        expect(isBoardComplete(board, solution, boardSize: 4), isFalse);
      });
    });

    group('getRowCells / getColCells / getBlockCells', () {
      test('getRowCells returns correct positions', () {
        final cells = getRowCells(2, boardSize: 9);
        expect(cells.length, equals(9));
        expect(cells[0], equals(const CellPosition(2, 0)));
        expect(cells[8], equals(const CellPosition(2, 8)));
      });

      test('getColCells returns correct positions', () {
        final cells = getColCells(5, boardSize: 9);
        expect(cells.length, equals(9));
        expect(cells[0], equals(const CellPosition(0, 5)));
        expect(cells[8], equals(const CellPosition(8, 5)));
      });

      test('getBlockCells returns correct positions for top-left block', () {
        final cells = getBlockCells(0, 0, boardSize: 9);
        expect(cells.length, equals(9));
        expect(cells, contains(const CellPosition(0, 0)));
        expect(cells, contains(const CellPosition(2, 2)));
      });

      test('getBlockCells returns correct positions for center block', () {
        final cells = getBlockCells(4, 4, boardSize: 9);
        expect(cells.length, equals(9));
        expect(cells, contains(const CellPosition(3, 3)));
        expect(cells, contains(const CellPosition(5, 5)));
      });
    });
  });
}
