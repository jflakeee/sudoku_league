import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/engine/board_config.dart';

void main() {
  group('BoardConfig', () {
    group('getBlockSize', () {
      test('returns 2x2 for board size 4', () {
        final bs = BoardConfig.getBlockSize(4);
        expect(bs, equals(const BlockSize(2, 2)));
      });

      test('returns 2x3 for board size 6', () {
        final bs = BoardConfig.getBlockSize(6);
        expect(bs, equals(const BlockSize(2, 3)));
      });

      test('returns 3x3 for board size 9', () {
        final bs = BoardConfig.getBlockSize(9);
        expect(bs, equals(const BlockSize(3, 3)));
      });

      test('returns 3x4 for board size 12', () {
        final bs = BoardConfig.getBlockSize(12);
        expect(bs, equals(const BlockSize(3, 4)));
      });

      test('returns 4x4 for board size 16', () {
        final bs = BoardConfig.getBlockSize(16);
        expect(bs, equals(const BlockSize(4, 4)));
      });

      test('throws ArgumentError for unsupported size', () {
        expect(() => BoardConfig.getBlockSize(5), throwsArgumentError);
        expect(() => BoardConfig.getBlockSize(0), throwsArgumentError);
        expect(() => BoardConfig.getBlockSize(25), throwsArgumentError);
      });
    });

    group('supportedSizes', () {
      test('returns all 5 supported sizes in sorted order', () {
        expect(BoardConfig.supportedSizes, equals([4, 6, 9, 12, 16]));
      });

      test('contains exactly 5 sizes', () {
        expect(BoardConfig.supportedSizes.length, equals(5));
      });
    });

    group('getEmptyCellRange', () {
      test('returns correct range for 9x9 easy', () {
        final (min, max) = BoardConfig.getEmptyCellRange(9, 'easy');
        expect(min, equals(36));
        expect(max, equals(40));
      });

      test('returns correct range for 9x9 master', () {
        final (min, max) = BoardConfig.getEmptyCellRange(9, 'master');
        expect(min, equals(56));
        expect(max, equals(60));
      });

      test('returns correct range for 4x4 normal', () {
        final (min, max) = BoardConfig.getEmptyCellRange(4, 'normal');
        expect(min, equals(7));
        expect(max, equals(8));
      });

      test('falls back to easy for unknown difficulty', () {
        final (min, max) = BoardConfig.getEmptyCellRange(9, 'unknown');
        final (easyMin, easyMax) = BoardConfig.getEmptyCellRange(9, 'easy');
        expect(min, equals(easyMin));
        expect(max, equals(easyMax));
      });

      test('throws ArgumentError for unsupported board size', () {
        expect(
          () => BoardConfig.getEmptyCellRange(7, 'easy'),
          throwsArgumentError,
        );
      });

      test('harder difficulties have more empty cells', () {
        final (easyMin, _) = BoardConfig.getEmptyCellRange(9, 'easy');
        final (masterMin, _) = BoardConfig.getEmptyCellRange(9, 'master');
        expect(masterMin, greaterThan(easyMin));
      });
    });

    group('getConfig', () {
      test('returns correct config for 9x9', () {
        final config = BoardConfig.getConfig(9);
        expect(config.size, equals(9));
        expect(config.numRange, equals(9));
        expect(config.totalCells, equals(81));
        expect(config.blockRows, equals(3));
        expect(config.blockCols, equals(3));
      });

      test('throws ArgumentError for unsupported size', () {
        expect(() => BoardConfig.getConfig(7), throwsArgumentError);
      });
    });
  });
}
