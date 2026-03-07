import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/engine/generator.dart';
import 'package:sudoku_league/core/engine/solver.dart';

void main() {
  group('Generator', () {
    group('4x4 puzzle generation', () {
      test('generates a valid 4x4 easy puzzle', () {
        final puzzle = generatePuzzle('easy', boardSize: 4, seed: 42);
        expect(puzzle.board.length, equals(4));
        expect(puzzle.solution.length, equals(4));
        expect(puzzle.given.length, equals(4));
        expect(puzzle.difficulty, equals('easy'));
      });

      test('4x4 puzzle has correct number of empty cells for easy', () {
        final puzzle = generatePuzzle('easy', boardSize: 4, seed: 42);
        int emptyCells = 0;
        for (final row in puzzle.board) {
          for (final cell in row) {
            if (cell == 0) emptyCells++;
          }
        }
        // easy 4x4: 5-6 empty cells
        expect(emptyCells, inInclusiveRange(5, 6));
      });

      test('4x4 puzzle has a unique solution', () {
        final puzzle = generatePuzzle('easy', boardSize: 4, seed: 42);
        final count = countSolutions(puzzle.board, boardSize: 4, limit: 2);
        expect(count, equals(1));
      });

      test('4x4 solution satisfies all constraints', () {
        final puzzle = generatePuzzle('easy', boardSize: 4, seed: 42);
        final sol = puzzle.solution;
        // Check rows
        for (int r = 0; r < 4; r++) {
          expect(sol[r].toSet().length, equals(4));
          expect(sol[r].every((v) => v >= 1 && v <= 4), isTrue);
        }
        // Check columns
        for (int c = 0; c < 4; c++) {
          final col = [for (int r = 0; r < 4; r++) sol[r][c]];
          expect(col.toSet().length, equals(4));
        }
      });
    });

    group('9x9 puzzle generation', () {
      test('generates a valid 9x9 easy puzzle', () {
        final puzzle = generatePuzzle('easy', boardSize: 9, seed: 100);
        expect(puzzle.board.length, equals(9));
        expect(puzzle.board[0].length, equals(9));
        expect(puzzle.variant, equals('standard'));
      });

      test('9x9 hard puzzle has more empty cells than easy', () {
        final easy = generatePuzzle('easy', boardSize: 9, seed: 200);
        final hard = generatePuzzle('hard', boardSize: 9, seed: 200);

        int countEmpty(List<List<int>> board) {
          int count = 0;
          for (final row in board) {
            for (final cell in row) {
              if (cell == 0) count++;
            }
          }
          return count;
        }

        expect(countEmpty(hard.board), greaterThan(countEmpty(easy.board)));
      });

      test('9x9 puzzle has a unique solution', () {
        final puzzle = generatePuzzle('normal', boardSize: 9, seed: 300);
        final count = countSolutions(puzzle.board, boardSize: 9, limit: 2);
        expect(count, equals(1));
      });

      test('given mask matches non-zero cells', () {
        final puzzle = generatePuzzle('easy', boardSize: 9, seed: 400);
        for (int r = 0; r < 9; r++) {
          for (int c = 0; c < 9; c++) {
            expect(puzzle.given[r][c], equals(puzzle.board[r][c] != 0));
          }
        }
      });

      test('solving the puzzle board yields the stored solution', () {
        final puzzle = generatePuzzle('easy', boardSize: 9, seed: 500);
        final solved = solve(puzzle.board, boardSize: 9);
        expect(solved, isNotNull);
        for (int r = 0; r < 9; r++) {
          for (int c = 0; c < 9; c++) {
            expect(solved![r][c], equals(puzzle.solution[r][c]));
          }
        }
      });
    });

    group('seeded generation', () {
      test('same seed produces identical puzzles', () {
        final p1 = generatePuzzle('easy', boardSize: 4, seed: 12345);
        final p2 = generatePuzzle('easy', boardSize: 4, seed: 12345);
        for (int r = 0; r < 4; r++) {
          for (int c = 0; c < 4; c++) {
            expect(p1.board[r][c], equals(p2.board[r][c]));
            expect(p1.solution[r][c], equals(p2.solution[r][c]));
          }
        }
      });

      test('different seeds produce different puzzles', () {
        final p1 = generatePuzzle('easy', boardSize: 4, seed: 111);
        final p2 = generatePuzzle('easy', boardSize: 4, seed: 222);
        // At least some cells should differ
        bool anyDiff = false;
        for (int r = 0; r < 4; r++) {
          for (int c = 0; c < 4; c++) {
            if (p1.solution[r][c] != p2.solution[r][c]) anyDiff = true;
          }
        }
        expect(anyDiff, isTrue);
      });
    });
  });
}
