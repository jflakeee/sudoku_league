import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/engine/solver.dart';
import 'package:sudoku_league/core/engine/board_config.dart';

void main() {
  /// Helper to create an empty board of the given size.
  List<List<int>> emptyBoard(int size) =>
      List.generate(size, (_) => List.filled(size, 0));

  group('Solver', () {
    group('solve - 4x4', () {
      test('solves an empty 4x4 board', () {
        final board = emptyBoard(4);
        final solution = solve(board, boardSize: 4);
        expect(solution, isNotNull);
        // Every cell should be filled (1-4)
        for (int r = 0; r < 4; r++) {
          for (int c = 0; c < 4; c++) {
            expect(solution![r][c], inInclusiveRange(1, 4));
          }
        }
      });

      test('solves a partially filled 4x4 board', () {
        final board = emptyBoard(4);
        board[0][0] = 1;
        board[0][1] = 2;
        board[1][2] = 1;

        final solution = solve(board, boardSize: 4);
        expect(solution, isNotNull);
        expect(solution![0][0], equals(1));
        expect(solution[0][1], equals(2));
        expect(solution[1][2], equals(1));
      });

      test('does not modify the original board', () {
        final board = emptyBoard(4);
        board[0][0] = 1;
        solve(board, boardSize: 4);
        // Row 1 should still be mostly zeros
        expect(board[1][0], equals(0));
      });
    });

    group('solve - 9x9', () {
      test('solves an empty 9x9 board', () {
        final board = emptyBoard(9);
        final solution = solve(board, boardSize: 9);
        expect(solution, isNotNull);
        for (int r = 0; r < 9; r++) {
          for (int c = 0; c < 9; c++) {
            expect(solution![r][c], inInclusiveRange(1, 9));
          }
        }
      });

      test('solves a partially filled 9x9 board', () {
        // Classic Sudoku partial puzzle
        final board = emptyBoard(9);
        board[0] = [5, 3, 0, 0, 7, 0, 0, 0, 0];
        board[1] = [6, 0, 0, 1, 9, 5, 0, 0, 0];
        board[2] = [0, 9, 8, 0, 0, 0, 0, 6, 0];
        board[3] = [8, 0, 0, 0, 6, 0, 0, 0, 3];
        board[4] = [4, 0, 0, 8, 0, 3, 0, 0, 1];
        board[5] = [7, 0, 0, 0, 2, 0, 0, 0, 6];
        board[6] = [0, 6, 0, 0, 0, 0, 2, 8, 0];
        board[7] = [0, 0, 0, 4, 1, 9, 0, 0, 5];
        board[8] = [0, 0, 0, 0, 8, 0, 0, 7, 9];

        final solution = solve(board, boardSize: 9);
        expect(solution, isNotNull);
        // Verify known values preserved
        expect(solution![0][0], equals(5));
        expect(solution[0][1], equals(3));
        expect(solution[0][4], equals(7));
      });

      test('validates solved board has unique digits in each row', () {
        final board = emptyBoard(9);
        final solution = solve(board, boardSize: 9)!;
        for (int r = 0; r < 9; r++) {
          expect(solution[r].toSet().length, equals(9));
        }
      });

      test('validates solved board has unique digits in each column', () {
        final board = emptyBoard(9);
        final solution = solve(board, boardSize: 9)!;
        for (int c = 0; c < 9; c++) {
          final col = [for (int r = 0; r < 9; r++) solution[r][c]];
          expect(col.toSet().length, equals(9));
        }
      });

      test('validates solved board has unique digits in each block', () {
        final board = emptyBoard(9);
        final solution = solve(board, boardSize: 9)!;
        for (int br = 0; br < 3; br++) {
          for (int bc = 0; bc < 3; bc++) {
            final block = <int>[];
            for (int r = br * 3; r < br * 3 + 3; r++) {
              for (int c = bc * 3; c < bc * 3 + 3; c++) {
                block.add(solution[r][c]);
              }
            }
            expect(block.toSet().length, equals(9));
          }
        }
      });
    });

    group('solve - unsolvable', () {
      test('returns null for an impossible board', () {
        final board = emptyBoard(4);
        // Place conflicting values: two 1s in the same row
        board[0][0] = 1;
        board[0][1] = 1;
        final solution = solve(board, boardSize: 4);
        expect(solution, isNull);
      });

      test('returns null for conflicting block', () {
        final board = emptyBoard(9);
        // Two 5s in the same block
        board[0][0] = 5;
        board[1][1] = 5;
        final solution = solve(board, boardSize: 9);
        expect(solution, isNull);
      });
    });

    group('getCandidates', () {
      test('returns all digits for an empty cell on an empty board', () {
        final board = emptyBoard(9);
        final candidates = getCandidates(board, 0, 0, boardSize: 9);
        expect(candidates, equals({1, 2, 3, 4, 5, 6, 7, 8, 9}));
      });

      test('excludes digits already in the same row', () {
        final board = emptyBoard(4);
        board[0][1] = 1;
        board[0][2] = 2;
        final candidates = getCandidates(board, 0, 0, boardSize: 4);
        expect(candidates.contains(1), isFalse);
        expect(candidates.contains(2), isFalse);
        expect(candidates.contains(3), isTrue);
        expect(candidates.contains(4), isTrue);
      });

      test('excludes digits already in the same column', () {
        final board = emptyBoard(4);
        board[1][0] = 3;
        board[2][0] = 4;
        final candidates = getCandidates(board, 0, 0, boardSize: 4);
        expect(candidates.contains(3), isFalse);
        expect(candidates.contains(4), isFalse);
      });

      test('excludes digits already in the same block', () {
        final board = emptyBoard(4);
        board[1][1] = 2;
        final candidates = getCandidates(board, 0, 0, boardSize: 4);
        expect(candidates.contains(2), isFalse);
      });

      test('returns empty set for a filled cell', () {
        final board = emptyBoard(4);
        board[0][0] = 1;
        final candidates = getCandidates(board, 0, 0, boardSize: 4);
        expect(candidates, isEmpty);
      });
    });

    group('countSolutions', () {
      test('returns 1 for a valid puzzle with unique solution', () {
        // Start with a solved 4x4 board, remove one cell
        final board = emptyBoard(4);
        final solution = solve(board, boardSize: 4)!;
        final puzzle = solution.map((r) => List<int>.from(r)).toList();
        puzzle[0][0] = 0;
        // A puzzle with all but one cell filled always has exactly 1 solution
        final count = countSolutions(puzzle, boardSize: 4, limit: 2);
        expect(count, equals(1));
      });

      test('returns > 1 for an empty board (many solutions)', () {
        final board = emptyBoard(4);
        final count = countSolutions(board, boardSize: 4, limit: 2);
        expect(count, equals(2)); // stops at limit
      });

      test('returns 0 for an impossible board', () {
        final board = emptyBoard(4);
        board[0][0] = 1;
        board[0][1] = 1; // conflict
        final count = countSolutions(board, boardSize: 4, limit: 2);
        expect(count, equals(0));
      });
    });

    group('isValid', () {
      test('returns true for a valid placement', () {
        final board = emptyBoard(4);
        expect(isValid(board, 0, 0, 1, boardSize: 4), isTrue);
      });

      test('returns false for row conflict', () {
        final board = emptyBoard(4);
        board[0][1] = 1;
        expect(isValid(board, 0, 0, 1, boardSize: 4), isFalse);
      });

      test('returns false for column conflict', () {
        final board = emptyBoard(4);
        board[1][0] = 1;
        expect(isValid(board, 0, 0, 1, boardSize: 4), isFalse);
      });

      test('returns false for block conflict', () {
        final board = emptyBoard(4);
        board[1][1] = 1;
        expect(isValid(board, 0, 0, 1, boardSize: 4), isFalse);
      });
    });
  });
}
