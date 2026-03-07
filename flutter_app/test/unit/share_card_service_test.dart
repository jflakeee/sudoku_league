import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/services/share_card_service.dart';

void main() {
  group('ShareCardData', () {
    test('formats time correctly', () {
      const data = ShareCardData(
        score: 1000,
        time: 125,
        mistakes: 2,
        difficulty: 'hard',
        variant: 'standard',
        boardSize: 9,
        won: true,
      );
      expect(data.formattedTime, '02:05');
    });

    test('formats zero time', () {
      const data = ShareCardData(
        score: 0,
        time: 0,
        mistakes: 0,
        difficulty: 'easy',
        variant: 'standard',
        boardSize: 4,
        won: false,
      );
      expect(data.formattedTime, '00:00');
    });

    test('returns difficulty label', () {
      const data = ShareCardData(
        score: 500,
        time: 60,
        mistakes: 0,
        difficulty: 'expert',
        variant: 'standard',
        boardSize: 9,
        won: true,
      );
      expect(data.difficultyLabel, '전문가');
    });

    test('returns variant label', () {
      const data = ShareCardData(
        score: 500,
        time: 60,
        mistakes: 0,
        difficulty: 'normal',
        variant: 'diagonal',
        boardSize: 9,
        won: true,
      );
      expect(data.variantLabel, '대각선');
    });

    test('returns standard variant label', () {
      const data = ShareCardData(
        score: 500,
        time: 60,
        mistakes: 0,
        difficulty: 'normal',
        variant: 'standard',
        boardSize: 9,
        won: true,
      );
      expect(data.variantLabel, '기본');
    });
  });

  group('ShareCardService', () {
    test('can be instantiated', () {
      const service = ShareCardService();
      expect(service, isNotNull);
    });
  });
}
