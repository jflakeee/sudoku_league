import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/engine/scorer.dart';
import 'package:sudoku_league/core/constants/game_constants.dart';

void main() {
  group('Scorer', () {
    group('getDifficultyMultiplier', () {
      test('returns 1.0 for easy', () {
        expect(getDifficultyMultiplier('easy'), equals(1.0));
      });

      test('returns 1.5 for normal', () {
        expect(getDifficultyMultiplier('normal'), equals(1.5));
      });

      test('returns 3.0 for master', () {
        expect(getDifficultyMultiplier('master'), equals(3.0));
      });

      test('returns 1.0 for unknown difficulty', () {
        expect(getDifficultyMultiplier('unknown'), equals(1.0));
      });
    });

    group('calculateCellScore', () {
      test('base score at time=0, no notes, easy difficulty', () {
        final score = calculateCellScore('easy', false, 0);
        // 250 * 1.0 * 1.0 * 1.0 = 250
        expect(score, equals(250));
      });

      test('higher difficulty gives higher score', () {
        final easy = calculateCellScore('easy', false, 0);
        final hard = calculateCellScore('hard', false, 0);
        expect(hard, greaterThan(easy));
      });

      test('notes penalty reduces score by 25%', () {
        final withoutNotes = calculateCellScore('easy', false, 0);
        final withNotes = calculateCellScore('easy', true, 0);
        // withNotes should be 75% of withoutNotes
        expect(withNotes, equals((withoutNotes * 0.75).floor()));
      });

      test('time decay reduces score over time', () {
        final fast = calculateCellScore('easy', false, 0);
        final slow = calculateCellScore('easy', false, 600);
        expect(slow, lessThan(fast));
      });

      test('time factor has a minimum of 0.5', () {
        final veryLate = calculateCellScore('easy', false, 100000);
        // 250 * 1.0 * 1.0 * 0.5 = 125
        expect(veryLate, equals(125));
      });

      test('master difficulty at time=0 gives 750', () {
        final score = calculateCellScore('master', false, 0);
        // 250 * 3.0 * 1.0 * 1.0 = 750
        expect(score, equals(750));
      });
    });

    group('calculateCompletionBonus', () {
      test('base bonus at time=0, no mistakes, easy', () {
        final bonus = calculateCompletionBonus('easy', 0, 0);
        // 1000 * 1.0 * 1.0 * 1.0 = 1000
        expect(bonus, equals(1000));
      });

      test('mistakes reduce bonus by 20% each', () {
        final noMistakes = calculateCompletionBonus('easy', 0, 0);
        final oneMistake = calculateCompletionBonus('easy', 1, 0);
        expect(oneMistake, equals((noMistakes * 0.8).floor()));
      });

      test('5 mistakes gives zero bonus', () {
        final bonus = calculateCompletionBonus('easy', 5, 0);
        expect(bonus, equals(0));
      });

      test('time decay reduces bonus', () {
        final fast = calculateCompletionBonus('easy', 0, 0);
        final slow = calculateCompletionBonus('easy', 0, 1800);
        expect(slow, lessThan(fast));
      });

      test('time factor has a minimum of 0.3', () {
        final veryLate = calculateCompletionBonus('easy', 0, 1000000);
        // 1000 * 1.0 * 1.0 * 0.3 = 300
        expect(veryLate, equals(300));
      });
    });

    group('calculateTimeAttackBonus', () {
      test('full time remaining gives maximum bonus', () {
        final bonus = calculateTimeAttackBonus('easy', 300, 300, 0);
        // 1500 * 1.0 * (1 + 1.0 * 2.0) * 1.0 = 1500 * 3.0 = 4500
        expect(bonus, equals(4500));
      });

      test('no time remaining gives base bonus', () {
        final bonus = calculateTimeAttackBonus('easy', 0, 300, 0);
        // 1500 * 1.0 * (1 + 0.0) * 1.0 = 1500
        expect(bonus, equals(1500));
      });

      test('mistakes reduce time attack bonus', () {
        final noMistakes = calculateTimeAttackBonus('easy', 150, 300, 0);
        final withMistakes = calculateTimeAttackBonus('easy', 150, 300, 2);
        expect(withMistakes, lessThan(noMistakes));
      });

      test('higher difficulty increases time attack bonus', () {
        final easy = calculateTimeAttackBonus('easy', 150, 300, 0);
        final master = calculateTimeAttackBonus('master', 150, 300, 0);
        expect(master, greaterThan(easy));
      });
    });
  });
}
