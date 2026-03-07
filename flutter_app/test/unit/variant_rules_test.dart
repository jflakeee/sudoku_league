import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/engine/variant_rules.dart';
import 'package:sudoku_league/core/engine/variants/standard_variant.dart';
import 'package:sudoku_league/core/engine/variants/diagonal_variant.dart';
import 'package:sudoku_league/core/engine/variants/anti_knight_variant.dart';
import 'package:sudoku_league/core/engine/variants/anti_king_variant.dart';
import 'package:sudoku_league/core/engine/variants/windoku_variant.dart';
import 'package:sudoku_league/core/engine/variants/even_odd_variant.dart';
import 'package:sudoku_league/core/engine/variants/killer_variant.dart';
import 'package:sudoku_league/core/models/cell.dart';
import 'package:sudoku_league/core/models/cage.dart';

void main() {
  setUp(() {
    VariantRegistry.clear();
    VariantRegistry.register(StandardVariant());
    VariantRegistry.register(DiagonalVariant());
    VariantRegistry.register(AntiKnightVariant());
    VariantRegistry.register(AntiKingVariant());
    VariantRegistry.register(WindokuVariant());
    VariantRegistry.register(EvenOddVariant());
    VariantRegistry.register(KillerVariant());
  });

  group('VariantRegistry', () {
    test('registers and retrieves variants by key', () {
      expect(VariantRegistry.get('standard'), isNotNull);
      expect(VariantRegistry.get('diagonal'), isNotNull);
      expect(VariantRegistry.get('anti-knight'), isNotNull);
      expect(VariantRegistry.get('anti-king'), isNotNull);
      expect(VariantRegistry.get('windoku'), isNotNull);
      expect(VariantRegistry.get('even-odd'), isNotNull);
      expect(VariantRegistry.get('killer'), isNotNull);
    });

    test('returns null for unregistered variant', () {
      expect(VariantRegistry.get('nonexistent'), isNull);
    });

    test('getAll returns all registered variants', () {
      final all = VariantRegistry.getAll();
      expect(all.length, equals(7));
    });

    test('clear removes all variants', () {
      VariantRegistry.clear();
      expect(VariantRegistry.getAll(), isEmpty);
      expect(VariantRegistry.get('standard'), isNull);
    });

    test('getAvailableVariants for 9x9 returns all 7', () {
      final available = VariantRegistry.getAvailableVariants(9);
      expect(available.length, equals(7));
      expect(available, contains('standard'));
      expect(available, contains('diagonal'));
      expect(available, contains('anti-knight'));
    });

    test('getAvailableVariants for 4x4 excludes 9x9-only variants', () {
      final available = VariantRegistry.getAvailableVariants(4);
      expect(available, contains('standard'));
      expect(available, contains('diagonal'));
      expect(available.contains('anti-knight'), isFalse);
      expect(available.contains('windoku'), isFalse);
      expect(available.contains('killer'), isFalse);
    });

    test('getExtraCells returns empty for unknown variant', () {
      final cells = VariantRegistry.getExtraCells('unknown', 0, 0, 9);
      expect(cells, isEmpty);
    });
  });

  group('StandardVariant', () {
    test('returns no extra cells', () {
      final variant = StandardVariant();
      final cells = variant.getExtraCells(0, 0, 9);
      expect(cells, isEmpty);
    });

    test('supports all board sizes', () {
      final variant = StandardVariant();
      expect(variant.supportedSizes, equals([4, 6, 9, 12, 16]));
    });
  });

  group('DiagonalVariant', () {
    final variant = DiagonalVariant();

    test('returns main diagonal cells for cell on main diagonal', () {
      // (0,0) is on the main diagonal
      final cells = variant.getExtraCells(0, 0, 9);
      // Should include (1,1), (2,2), ..., (8,8) but NOT (0,0) itself
      expect(cells.length, equals(8));
      expect(cells, contains(const CellPosition(1, 1)));
      expect(cells, contains(const CellPosition(8, 8)));
      expect(cells.any((c) => c.row == 0 && c.col == 0), isFalse);
    });

    test('returns anti-diagonal cells for cell on anti-diagonal', () {
      // (0,8) is on the anti-diagonal of a 9x9
      final cells = variant.getExtraCells(0, 8, 9);
      expect(cells.length, equals(8));
      expect(cells, contains(const CellPosition(1, 7)));
      expect(cells, contains(const CellPosition(8, 0)));
    });

    test('returns both diagonals for center cell of 9x9', () {
      // (4,4) is on both diagonals
      final cells = variant.getExtraCells(4, 4, 9);
      // 8 from main + 8 from anti - but (4,4) is excluded from both
      expect(cells.length, equals(16));
    });

    test('returns no extra cells for non-diagonal cell', () {
      // (0,1) is not on any diagonal
      final cells = variant.getExtraCells(0, 1, 9);
      expect(cells, isEmpty);
    });

    test('getVisualStyle returns "diagonal" for diagonal cells', () {
      expect(variant.getVisualStyle(0, 0, 9), equals('diagonal'));
      expect(variant.getVisualStyle(0, 8, 9), equals('diagonal'));
      expect(variant.getVisualStyle(4, 4, 9), equals('diagonal'));
    });

    test('getVisualStyle returns null for non-diagonal cells', () {
      expect(variant.getVisualStyle(0, 1, 9), isNull);
      expect(variant.getVisualStyle(1, 3, 9), isNull);
    });
  });

  group('AntiKnightVariant', () {
    final variant = AntiKnightVariant();

    test('returns all 8 knight moves from center', () {
      // From (4,4), all 8 knight moves are within bounds
      final cells = variant.getExtraCells(4, 4, 9);
      expect(cells.length, equals(8));
      expect(cells, contains(const CellPosition(2, 3))); // -2, -1
      expect(cells, contains(const CellPosition(2, 5))); // -2, +1
      expect(cells, contains(const CellPosition(3, 2))); // -1, -2
      expect(cells, contains(const CellPosition(3, 6))); // -1, +2
      expect(cells, contains(const CellPosition(5, 2))); // +1, -2
      expect(cells, contains(const CellPosition(5, 6))); // +1, +2
      expect(cells, contains(const CellPosition(6, 3))); // +2, -1
      expect(cells, contains(const CellPosition(6, 5))); // +2, +1
    });

    test('clips moves at board edges', () {
      // From (0,0), only 2 knight moves are within bounds
      final cells = variant.getExtraCells(0, 0, 9);
      expect(cells.length, equals(2));
      expect(cells, contains(const CellPosition(1, 2)));
      expect(cells, contains(const CellPosition(2, 1)));
    });

    test('only supports 9x9', () {
      expect(variant.supportedSizes, equals([9]));
    });
  });

  group('AntiKingVariant', () {
    final variant = AntiKingVariant();

    test('returns 4 diagonal-adjacent cells from center', () {
      final cells = variant.getExtraCells(4, 4, 9);
      expect(cells.length, equals(4));
      expect(cells, contains(const CellPosition(3, 3))); // -1, -1
      expect(cells, contains(const CellPosition(3, 5))); // -1, +1
      expect(cells, contains(const CellPosition(5, 3))); // +1, -1
      expect(cells, contains(const CellPosition(5, 5))); // +1, +1
    });

    test('clips cells at corner', () {
      // From (0,0), only 1 diagonal neighbor within bounds
      final cells = variant.getExtraCells(0, 0, 9);
      expect(cells.length, equals(1));
      expect(cells, contains(const CellPosition(1, 1)));
    });

    test('clips cells at edge', () {
      // From (0,4), 2 diagonal neighbors
      final cells = variant.getExtraCells(0, 4, 9);
      expect(cells.length, equals(2));
      expect(cells, contains(const CellPosition(1, 3)));
      expect(cells, contains(const CellPosition(1, 5)));
    });

    test('only supports 9x9', () {
      expect(variant.supportedSizes, equals([9]));
    });
  });

  group('WindokuVariant', () {
    final variant = WindokuVariant();

    test('returns window cells for cell inside window 1', () {
      // Window 1: rows 1-3, cols 1-3. Cell (1,1) is inside.
      final cells = variant.getExtraCells(1, 1, 9);
      // 3x3 = 9 cells minus self = 8
      expect(cells.length, equals(8));
      expect(cells, contains(const CellPosition(1, 2)));
      expect(cells, contains(const CellPosition(3, 3)));
    });

    test('returns no extra cells for cell outside all windows', () {
      // (0,0) is not in any windoku window
      final cells = variant.getExtraCells(0, 0, 9);
      expect(cells, isEmpty);
    });

    test('returns no extra cells for non-9x9', () {
      final cells = variant.getExtraCells(1, 1, 4);
      expect(cells, isEmpty);
    });

    test('cell in window 4 returns correct cells', () {
      // Window 4: rows 5-7, cols 5-7. Cell (6,6) is inside.
      final cells = variant.getExtraCells(6, 6, 9);
      expect(cells.length, equals(8));
      expect(cells, contains(const CellPosition(5, 5)));
      expect(cells, contains(const CellPosition(7, 7)));
    });

    test('getVisualStyle returns windoku-window for cells in windows', () {
      expect(variant.getVisualStyle(1, 1, 9), equals('windoku-window'));
      expect(variant.getVisualStyle(5, 5, 9), equals('windoku-window'));
    });

    test('getVisualStyle returns null for cells outside windows', () {
      expect(variant.getVisualStyle(0, 0, 9), isNull);
      expect(variant.getVisualStyle(4, 4, 9), isNull);
    });

    test('only supports 9x9', () {
      expect(variant.supportedSizes, equals([9]));
    });
  });

  group('EvenOddVariant', () {
    final variant = EvenOddVariant();

    test('returns no extra cells (parity only)', () {
      final cells = variant.getExtraCells(0, 0, 9);
      expect(cells, isEmpty);
    });

    test('isValueAllowed permits odd value in odd-constrained cell', () {
      final map = List.generate(9, (_) => List.filled(9, 0));
      map[0][0] = 1; // odd constraint
      expect(EvenOddVariant.isValueAllowed(3, 0, 0, map), isTrue);
      expect(EvenOddVariant.isValueAllowed(5, 0, 0, map), isTrue);
    });

    test('isValueAllowed rejects even value in odd-constrained cell', () {
      final map = List.generate(9, (_) => List.filled(9, 0));
      map[0][0] = 1; // odd constraint
      expect(EvenOddVariant.isValueAllowed(2, 0, 0, map), isFalse);
      expect(EvenOddVariant.isValueAllowed(4, 0, 0, map), isFalse);
    });

    test('isValueAllowed permits even value in even-constrained cell', () {
      final map = List.generate(9, (_) => List.filled(9, 0));
      map[0][0] = 2; // even constraint
      expect(EvenOddVariant.isValueAllowed(2, 0, 0, map), isTrue);
      expect(EvenOddVariant.isValueAllowed(8, 0, 0, map), isTrue);
    });

    test('isValueAllowed rejects odd value in even-constrained cell', () {
      final map = List.generate(9, (_) => List.filled(9, 0));
      map[0][0] = 2; // even constraint
      expect(EvenOddVariant.isValueAllowed(1, 0, 0, map), isFalse);
      expect(EvenOddVariant.isValueAllowed(9, 0, 0, map), isFalse);
    });

    test('isValueAllowed permits any value when no constraint', () {
      final map = List.generate(9, (_) => List.filled(9, 0));
      expect(EvenOddVariant.isValueAllowed(1, 0, 0, map), isTrue);
      expect(EvenOddVariant.isValueAllowed(2, 0, 0, map), isTrue);
    });

    test('isValueAllowed permits value=0 always', () {
      final map = List.generate(9, (_) => List.filled(9, 0));
      map[0][0] = 1;
      expect(EvenOddVariant.isValueAllowed(0, 0, 0, map), isTrue);
    });

    test('hasExtraData is true', () {
      expect(variant.hasExtraData, isTrue);
    });
  });

  group('KillerVariant', () {
    final variant = KillerVariant();

    test('returns cage peers when cell is in a cage', () {
      final cages = [
        Cage(
          cells: [
            const CellPosition(0, 0),
            const CellPosition(0, 1),
            const CellPosition(1, 0),
          ],
          sum: 10,
        ),
      ];
      final cells =
          variant.getExtraCells(0, 0, 9, extraData: cages);
      expect(cells.length, equals(2));
      expect(cells, contains(const CellPosition(0, 1)));
      expect(cells, contains(const CellPosition(1, 0)));
    });

    test('returns empty when cell is not in any cage', () {
      final cages = [
        Cage(
          cells: [
            const CellPosition(0, 0),
            const CellPosition(0, 1),
          ],
          sum: 5,
        ),
      ];
      final cells =
          variant.getExtraCells(5, 5, 9, extraData: cages);
      expect(cells, isEmpty);
    });

    test('returns empty when no extraData provided', () {
      final cells = variant.getExtraCells(0, 0, 9);
      expect(cells, isEmpty);
    });

    test('validateCageSum returns true for valid complete cage', () {
      final cage = Cage(
        cells: [
          const CellPosition(0, 0),
          const CellPosition(0, 1),
        ],
        sum: 7,
      );
      final board = List.generate(9, (_) => List.filled(9, 0));
      board[0][0] = 3;
      board[0][1] = 4;
      expect(KillerVariant.validateCageSum(cage, board), isTrue);
    });

    test('validateCageSum returns false for wrong sum', () {
      final cage = Cage(
        cells: [
          const CellPosition(0, 0),
          const CellPosition(0, 1),
        ],
        sum: 10,
      );
      final board = List.generate(9, (_) => List.filled(9, 0));
      board[0][0] = 3;
      board[0][1] = 4;
      expect(KillerVariant.validateCageSum(cage, board), isFalse);
    });

    test('validateCageSum returns false for duplicate values', () {
      final cage = Cage(
        cells: [
          const CellPosition(0, 0),
          const CellPosition(0, 1),
        ],
        sum: 6,
      );
      final board = List.generate(9, (_) => List.filled(9, 0));
      board[0][0] = 3;
      board[0][1] = 3;
      expect(KillerVariant.validateCageSum(cage, board), isFalse);
    });

    test('validateCageSum returns null for incomplete cage', () {
      final cage = Cage(
        cells: [
          const CellPosition(0, 0),
          const CellPosition(0, 1),
        ],
        sum: 7,
      );
      final board = List.generate(9, (_) => List.filled(9, 0));
      board[0][0] = 3;
      // board[0][1] is 0 (empty)
      expect(KillerVariant.validateCageSum(cage, board), isNull);
    });

    test('hasExtraData is true', () {
      expect(variant.hasExtraData, isTrue);
    });

    test('only supports 9x9', () {
      expect(variant.supportedSizes, equals([9]));
    });
  });
}
