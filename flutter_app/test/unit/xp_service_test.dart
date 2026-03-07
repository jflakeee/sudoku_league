import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/services/xp_service.dart';

void main() {
  const xpService = XPService();

  group('XPService', () {
    group('calculateGameXP', () {
      test('returns base XP for easy standard game', () {
        final xp = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1, // not perfect
          timeSeconds: 600, // at median, no speed bonus
        );
        // base=20, multiplier=1.0 (no bonuses apply)
        expect(xp, equals(20));
      });

      test('master difficulty gives higher base XP', () {
        final easy = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 1800,
        );
        final master = xpService.calculateGameXP(
          difficulty: 'master',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 1800,
        );
        expect(master, greaterThan(easy));
      });

      test('time attack mode applies 1.5x multiplier', () {
        final classic = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 600,
        );
        final timeAttack = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'timeAttack',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 600,
        );
        expect(timeAttack, equals((classic * 1.5).round()));
      });

      test('non-standard variant applies 1.3x multiplier', () {
        final standard = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 600,
        );
        final diagonal = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'diagonal',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 600,
        );
        expect(diagonal, equals((standard * 1.3).round()));
      });

      test('perfect game (0 mistakes) applies 1.5x multiplier', () {
        final withMistakes = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 600,
        );
        final perfect = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 0,
          timeSeconds: 600,
        );
        expect(perfect, equals((withMistakes * 1.5).round()));
      });

      test('speed bonus applies when under median time', () {
        // median for easy = 300
        final slow = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 300,
        );
        final fast = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 100,
        );
        expect(fast, greaterThan(slow));
      });

      test('large board 16x16 applies 1.5x multiplier', () {
        final normal = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 9,
          mistakes: 1,
          timeSeconds: 600,
        );
        final large = xpService.calculateGameXP(
          difficulty: 'easy',
          mode: 'classic',
          variant: 'standard',
          boardSize: 16,
          mistakes: 1,
          timeSeconds: 600,
        );
        expect(large, equals((normal * 1.5).round()));
      });
    });

    group('getLevelInfo', () {
      test('0 XP is level 1', () {
        final info = xpService.getLevelInfo(0);
        expect(info.level, equals(1));
        expect(info.currentXP, equals(0));
      });

      test('large XP reaches high level', () {
        final info = xpService.getLevelInfo(1000000);
        expect(info.level, greaterThan(1));
        expect(info.level, lessThanOrEqualTo(99));
      });

      test('progress is between 0 and 1', () {
        final info = xpService.getLevelInfo(500);
        expect(info.progress, inInclusiveRange(0.0, 1.0));
      });
    });

    group('addXP', () {
      test('increases total XP', () {
        final user = const UserXp(totalXP: 100);
        final result = xpService.addXP(user, 50);
        expect(result.totalXP, equals(150));
        expect(result.earnedXP, equals(50));
      });

      test('detects level up', () {
        // Level 1 to level 2 threshold
        final xpForLevel2 = xpService.xpForLevel(2);
        final user = UserXp(totalXP: xpForLevel2 - 1);
        final result = xpService.addXP(user, 2);
        expect(result.leveledUp, isTrue);
        expect(result.level, equals(2));
        expect(result.oldLevel, equals(1));
      });

      test('no level up when XP insufficient', () {
        final user = const UserXp(totalXP: 0);
        final result = xpService.addXP(user, 1);
        expect(result.leveledUp, isFalse);
        expect(result.level, equals(1));
      });
    });

    group('xpForLevel', () {
      test('level 1 requires 0 XP', () {
        expect(xpService.xpForLevel(1), equals(0));
      });

      test('level 2 requires positive XP', () {
        expect(xpService.xpForLevel(2), greaterThan(0));
      });

      test('higher levels require more XP', () {
        expect(
          xpService.xpForLevel(10),
          greaterThan(xpService.xpForLevel(5)),
        );
      });
    });
  });
}
