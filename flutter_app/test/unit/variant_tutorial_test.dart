import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/models/variant_tutorial.dart';

void main() {
  group('variantTutorials', () {
    test('contains tutorials for 6 variants', () {
      expect(variantTutorials.length, 6);
      expect(variantTutorials.containsKey('diagonal'), true);
      expect(variantTutorials.containsKey('anti-knight'), true);
      expect(variantTutorials.containsKey('anti-king'), true);
      expect(variantTutorials.containsKey('even-odd'), true);
      expect(variantTutorials.containsKey('windoku'), true);
      expect(variantTutorials.containsKey('killer'), true);
    });

    test('does not contain standard variant tutorial', () {
      expect(variantTutorials.containsKey('standard'), false);
    });

    test('each tutorial has at least 1 step', () {
      for (final entry in variantTutorials.entries) {
        expect(entry.value.steps.isNotEmpty, true,
            reason: '${entry.key} should have at least 1 step');
      }
    });

    test('each tutorial has valid variant key', () {
      for (final entry in variantTutorials.entries) {
        expect(entry.value.variantKey, entry.key);
      }
    });

    test('each tutorial has non-empty name and introduction', () {
      for (final entry in variantTutorials.entries) {
        expect(entry.value.variantName.isNotEmpty, true);
        expect(entry.value.introduction.isNotEmpty, true);
      }
    });

    test('diagonal tutorial has 3 steps', () {
      final tutorial = variantTutorials['diagonal']!;
      expect(tutorial.steps.length, 3);
    });

    test('killer tutorial has 2 steps', () {
      final tutorial = variantTutorials['killer']!;
      expect(tutorial.steps.length, 2);
    });

    test('each step has valid board dimensions', () {
      for (final entry in variantTutorials.entries) {
        for (final step in entry.value.steps) {
          final boardSize = step.board.length;
          expect(boardSize, greaterThan(0));
          for (final row in step.board) {
            expect(row.length, boardSize,
                reason: '${entry.key} board row should match size');
          }
        }
      }
    });

    test('each step with targetCell has valid targetValue', () {
      for (final entry in variantTutorials.entries) {
        for (final step in entry.value.steps) {
          if (step.targetCell != null) {
            expect(step.targetValue, isNotNull,
                reason: '${entry.key} step with target cell needs value');
            expect(step.targetValue, greaterThan(0));
          }
        }
      }
    });

    test('target values match solution', () {
      for (final entry in variantTutorials.entries) {
        for (final step in entry.value.steps) {
          if (step.targetCell != null && step.targetValue != null) {
            final r = step.targetCell!.row;
            final c = step.targetCell!.col;
            expect(
              step.solution[r][c],
              step.targetValue,
              reason:
                  '${entry.key} target value should match solution at ($r,$c)',
            );
          }
        }
      }
    });
  });
}
