import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/services/daily_seed_service.dart';

void main() {
  const seedService = DailySeedService();

  group('DailySeedService', () {
    group('getDailySeed', () {
      test('same date produces same seed', () {
        final date = DateTime(2026, 3, 6);
        final seed1 = seedService.getDailySeed(date);
        final seed2 = seedService.getDailySeed(date);
        expect(seed1, equals(seed2));
      });

      test('different dates produce different seeds', () {
        final date1 = DateTime(2026, 3, 6);
        final date2 = DateTime(2026, 3, 7);
        expect(
          seedService.getDailySeed(date1),
          isNot(equals(seedService.getDailySeed(date2))),
        );
      });

      test('seed is a non-negative integer', () {
        final seed = seedService.getDailySeed(DateTime(2026, 1, 1));
        expect(seed, greaterThanOrEqualTo(0));
      });
    });

    group('getDailyDifficulty', () {
      test('cycles through 5 difficulties based on day of month', () {
        // Day 1 -> easy (index 0)
        expect(
          seedService.getDailyDifficulty(DateTime(2026, 1, 1)),
          equals('easy'),
        );
        // Day 2 -> normal (index 1)
        expect(
          seedService.getDailyDifficulty(DateTime(2026, 1, 2)),
          equals('normal'),
        );
        // Day 6 -> same as day 1 (cycle of 5)
        expect(
          seedService.getDailyDifficulty(DateTime(2026, 1, 6)),
          equals('easy'),
        );
      });
    });

    group('getDailyVariant', () {
      test('Sunday returns standard', () {
        // 2026-03-01 is Sunday
        final sunday = DateTime(2026, 3, 1); // Sunday
        expect(
          seedService.getDailyVariant(sunday),
          equals('standard'),
        );
      });

      test('Tuesday returns diagonal', () {
        // 2026-03-03 is Tuesday
        final tuesday = DateTime(2026, 3, 3);
        expect(
          seedService.getDailyVariant(tuesday),
          equals('diagonal'),
        );
      });
    });

    group('seededRandom', () {
      test('same seed produces same sequence', () {
        final rng1 = seedService.seededRandom(42);
        final rng2 = seedService.seededRandom(42);
        for (int i = 0; i < 10; i++) {
          expect(rng1(), equals(rng2()));
        }
      });

      test('produces values in [0, 1)', () {
        final rng = seedService.seededRandom(12345);
        for (int i = 0; i < 100; i++) {
          final val = rng();
          expect(val, greaterThanOrEqualTo(0.0));
          expect(val, lessThan(1.0));
        }
      });
    });

    group('getDateKey', () {
      test('formats date as YYYY-MM-DD', () {
        expect(
          seedService.getDateKey(DateTime(2026, 3, 6)),
          equals('2026-03-06'),
        );
      });

      test('pads single-digit month and day', () {
        expect(
          seedService.getDateKey(DateTime(2026, 1, 5)),
          equals('2026-01-05'),
        );
      });
    });
  });
}
