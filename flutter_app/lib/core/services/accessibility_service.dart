/// Accessibility Service (P2-06)
///
/// Provides accessibility support including:
/// - Color-blind friendly patterns/symbols for cell states
/// - Large text mode scaling
/// - Screen reader (TalkBack/VoiceOver) label generation
/// - High-contrast mode support

class AccessibilityService {
  const AccessibilityService();

  /// Get a screen reader label for a cell.
  String getCellLabel({
    required int row,
    required int col,
    required int value,
    required bool isGiven,
    required bool isSelected,
    required List<int> notes,
    required int boardSize,
  }) {
    final position = '${row + 1}행 ${col + 1}열';

    if (value > 0) {
      final prefix = isGiven ? '고정 숫자' : '입력한 숫자';
      return '$position, $prefix $value${isSelected ? ', 선택됨' : ''}';
    }

    if (notes.isNotEmpty) {
      final noteStr = notes.join(', ');
      return '$position, 메모: $noteStr${isSelected ? ', 선택됨' : ''}';
    }

    return '$position, 빈 칸${isSelected ? ', 선택됨' : ''}';
  }

  /// Get a screen reader label for a number pad button.
  String getNumberPadLabel(int number, int remaining) {
    if (remaining <= 0) {
      return '숫자 $number, 모두 배치됨';
    }
    return '숫자 $number, $remaining개 남음';
  }

  /// Get a screen reader label for a toolbar button.
  String getToolbarLabel(String tool, {bool isActive = false}) {
    final labels = {
      'undo': '되돌리기',
      'erase': '지우기',
      'note': '메모 모드${isActive ? ' 켜짐' : ' 꺼짐'}',
      'marking': '마킹 모드${isActive ? ' 켜짐' : ' 꺼짐'}',
      'hint': '힌트 사용',
      'autoNote': '자동 메모',
    };
    return labels[tool] ?? tool;
  }

  /// Get a color-blind safe symbol for a marking color.
  String getColorBlindSymbol(int colorIndex) {
    const symbols = ['', '●', '▲', '■', '◆', '★', '♥', '✦', '⬟'];
    if (colorIndex < 0 || colorIndex >= symbols.length) return '';
    return symbols[colorIndex];
  }

  /// Get a pattern description for even-odd cells (color-blind mode).
  String getEvenOddPattern(int evenOddValue) {
    switch (evenOddValue) {
      case 1:
        return '홀수 칸 (사선 패턴)';
      case 2:
        return '짝수 칸 (점 패턴)';
      default:
        return '';
    }
  }

  /// Calculate effective text scale factor.
  double getEffectiveTextScale({
    required double systemScale,
    required bool largeTextEnabled,
  }) {
    if (largeTextEnabled) {
      return (systemScale * 1.3).clamp(1.0, 2.0);
    }
    return systemScale.clamp(1.0, 1.5);
  }
}
