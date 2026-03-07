import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/services/accessibility_service.dart';

void main() {
  const service = AccessibilityService();

  group('getCellLabel', () {
    test('returns label for given cell with value', () {
      final label = service.getCellLabel(
        row: 0, col: 0, value: 5, isGiven: true,
        isSelected: false, notes: [], boardSize: 9,
      );
      expect(label, contains('고정 숫자'));
      expect(label, contains('5'));
      expect(label, contains('1행 1열'));
    });

    test('returns label for user-input cell', () {
      final label = service.getCellLabel(
        row: 2, col: 3, value: 7, isGiven: false,
        isSelected: false, notes: [], boardSize: 9,
      );
      expect(label, contains('입력한 숫자'));
      expect(label, contains('7'));
    });

    test('returns label for selected cell', () {
      final label = service.getCellLabel(
        row: 0, col: 0, value: 5, isGiven: true,
        isSelected: true, notes: [], boardSize: 9,
      );
      expect(label, contains('선택됨'));
    });

    test('returns label for cell with notes', () {
      final label = service.getCellLabel(
        row: 4, col: 5, value: 0, isGiven: false,
        isSelected: false, notes: [1, 3, 7], boardSize: 9,
      );
      expect(label, contains('메모'));
      expect(label, contains('1, 3, 7'));
    });

    test('returns label for empty cell', () {
      final label = service.getCellLabel(
        row: 0, col: 0, value: 0, isGiven: false,
        isSelected: false, notes: [], boardSize: 9,
      );
      expect(label, contains('빈 칸'));
    });
  });

  group('getNumberPadLabel', () {
    test('returns label with remaining count', () {
      final label = service.getNumberPadLabel(5, 3);
      expect(label, contains('5'));
      expect(label, contains('3개 남음'));
    });

    test('returns completed label when none remaining', () {
      final label = service.getNumberPadLabel(9, 0);
      expect(label, contains('모두 배치됨'));
    });
  });

  group('getToolbarLabel', () {
    test('returns Korean label for undo', () {
      expect(service.getToolbarLabel('undo'), '되돌리기');
    });

    test('returns active state for note mode', () {
      expect(service.getToolbarLabel('note', isActive: true),
          contains('켜짐'));
    });

    test('returns inactive state for note mode', () {
      expect(service.getToolbarLabel('note', isActive: false),
          contains('꺼짐'));
    });
  });

  group('getColorBlindSymbol', () {
    test('returns empty for index 0', () {
      expect(service.getColorBlindSymbol(0), '');
    });

    test('returns symbol for valid index', () {
      expect(service.getColorBlindSymbol(1), '●');
      expect(service.getColorBlindSymbol(2), '▲');
      expect(service.getColorBlindSymbol(3), '■');
    });

    test('returns empty for out of range', () {
      expect(service.getColorBlindSymbol(99), '');
    });
  });

  group('getEffectiveTextScale', () {
    test('returns system scale by default', () {
      final scale = service.getEffectiveTextScale(
        systemScale: 1.0, largeTextEnabled: false,
      );
      expect(scale, 1.0);
    });

    test('increases scale when large text enabled', () {
      final scale = service.getEffectiveTextScale(
        systemScale: 1.0, largeTextEnabled: true,
      );
      expect(scale, 1.3);
    });

    test('clamps scale to maximum', () {
      final scale = service.getEffectiveTextScale(
        systemScale: 2.0, largeTextEnabled: true,
      );
      expect(scale, 2.0);
    });

    test('clamps regular scale to max 1.5', () {
      final scale = service.getEffectiveTextScale(
        systemScale: 2.0, largeTextEnabled: false,
      );
      expect(scale, 1.5);
    });
  });
}
