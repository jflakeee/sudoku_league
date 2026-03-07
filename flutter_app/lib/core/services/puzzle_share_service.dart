/// Puzzle Share Service
///
/// Encodes/decodes puzzles for URL-based sharing and generates
/// Wordle-style emoji grids for result sharing.
/// Ported from `src/js/utils/puzzle-share.js` and `src/js/utils/share.js`.

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

// ---------------------------------------------------------------------------
// Share result type
// ---------------------------------------------------------------------------

/// Result of a share attempt.
enum ShareResultType {
  /// Successfully shared via OS share sheet.
  shared,

  /// Copied to clipboard.
  copied,

  /// Share failed.
  failed,
}

// ---------------------------------------------------------------------------
// Decoded puzzle data
// ---------------------------------------------------------------------------

/// Data decoded from a shared puzzle code.
class DecodedPuzzle {
  /// Initial puzzle board (0 = empty).
  final List<List<int>> puzzle;

  /// Complete solution.
  final List<List<int>> solution;

  /// Given cell flags (true = pre-filled).
  final List<List<bool>> given;

  /// Board dimension.
  final int boardSize;

  /// Variant identifier.
  final String variant;

  const DecodedPuzzle({
    required this.puzzle,
    required this.solution,
    required this.given,
    required this.boardSize,
    required this.variant,
  });
}

// ---------------------------------------------------------------------------
// PuzzleShareService
// ---------------------------------------------------------------------------

/// Service for puzzle encoding/decoding and result sharing.
class PuzzleShareService {
  const PuzzleShareService();

  // -----------------------------------------------------------------------
  // Puzzle encoding/decoding (puzzle-share.js)
  // -----------------------------------------------------------------------

  /// Encode a puzzle into a compact URL-safe Base64 string.
  ///
  /// For boardSize > 9, uses 2-char hex to handle values 10+.
  String encodePuzzle({
    required List<List<int>> puzzle,
    required List<List<int>> solution,
    required int boardSize,
    String variant = 'standard',
  }) {
    final flat = puzzle.expand((row) => row).toList();
    final flatSol = solution.expand((row) => row).toList();

    String Function(int) hexFn;
    if (boardSize > 9) {
      hexFn = (n) => n.toRadixString(16).padLeft(2, '0');
    } else {
      hexFn = (n) => n.toRadixString(16);
    }

    final encoded = flat.map(hexFn).join('');
    final encodedSol = flatSol.map(hexFn).join('');

    final data = <String, dynamic>{
      'p': encoded,
      's': encodedSol,
      'b': boardSize,
    };

    if (variant != 'standard') {
      data['v'] = variant;
    }

    final jsonStr = jsonEncode(data);
    return base64Encode(utf8.encode(jsonStr));
  }

  /// Decode a puzzle code back into puzzle data.
  ///
  /// Returns null if the code is invalid.
  DecodedPuzzle? decodePuzzle(String code) {
    try {
      final jsonStr = utf8.decode(base64Decode(code));
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      final boardSize = (data['b'] as int?) ?? 9;

      final pStr = data['p'] as String?;
      final sStr = data['s'] as String?;
      if (pStr == null || sStr == null) return null;

      List<int> flatPuzzle;
      List<int> flatSolution;

      if (boardSize > 9) {
        // Two-char hex encoding
        flatPuzzle = [];
        for (int i = 0; i < pStr.length; i += 2) {
          flatPuzzle.add(int.parse(pStr.substring(i, i + 2), radix: 16));
        }
        flatSolution = [];
        for (int i = 0; i < sStr.length; i += 2) {
          flatSolution.add(int.parse(sStr.substring(i, i + 2), radix: 16));
        }
      } else {
        // Single-char hex encoding
        flatPuzzle = pStr.split('').map((c) => int.parse(c, radix: 16)).toList();
        flatSolution =
            sStr.split('').map((c) => int.parse(c, radix: 16)).toList();
      }

      // Validate sizes
      final expectedLen = boardSize * boardSize;
      if (flatPuzzle.length != expectedLen ||
          flatSolution.length != expectedLen) {
        return null;
      }

      // Reshape to 2D
      final puzzle = <List<int>>[];
      final solution = <List<int>>[];
      final given = <List<bool>>[];
      for (int r = 0; r < boardSize; r++) {
        final start = r * boardSize;
        final end = start + boardSize;
        puzzle.add(flatPuzzle.sublist(start, end));
        solution.add(flatSolution.sublist(start, end));
        given.add(flatPuzzle.sublist(start, end).map((v) => v > 0).toList());
      }

      return DecodedPuzzle(
        puzzle: puzzle,
        solution: solution,
        given: given,
        boardSize: boardSize,
        variant: (data['v'] as String?) ?? 'standard',
      );
    } catch (_) {
      return null;
    }
  }

  // -----------------------------------------------------------------------
  // Result sharing (share.js)
  // -----------------------------------------------------------------------

  /// Difficulty emoji map.
  static const Map<String, String> _diffEmoji = {
    'easy': '\uD83D\uDFE2', // green circle
    'normal': '\uD83D\uDFE1', // yellow circle
    'hard': '\uD83D\uDFE0', // orange circle
    'expert': '\uD83D\uDD34', // red circle
    'master': '\uD83D\uDC80', // skull
  };

  /// Difficulty display labels.
  static const Map<String, String> _diffLabels = {
    'easy': 'Easy',
    'normal': 'Normal',
    'hard': 'Hard',
    'expert': 'Expert',
    'master': 'Master',
  };

  /// Variant display names.
  static const Map<String, String> _variantNames = {
    'diagonal': '\uB300\uAC01\uC120',
    'anti-knight': '\uB098\uC774\uD2B8',
    'anti-king': '\uD0B9',
    'windoku': '\uC708\uB3C4\uCFE0',
    'even-odd': '\uC9DD\uC218/\uD640\uC218',
    'killer': '\uD0AC\uB7EC',
  };

  /// Generate a Wordle-style share text for a completed puzzle.
  ///
  /// [givenGrid] - 2D bool grid (true = pre-filled cell).
  /// [boardSize] - Board dimension.
  /// [difficulty] - Difficulty key.
  /// [mode] - Game mode ('classic', 'timeAttack').
  /// [variant] - Variant name.
  /// [timeSeconds] - Time taken in seconds.
  /// [mistakes] - Number of mistakes.
  String generateShareText({
    required List<List<bool>> givenGrid,
    required int boardSize,
    required String difficulty,
    required String mode,
    required String variant,
    required int timeSeconds,
    required int mistakes,
  }) {
    final lines = <String>[];

    // Header line
    final emoji = _diffEmoji[difficulty] ?? '';
    final label = _diffLabels[difficulty] ?? difficulty;
    lines.add('\uD83E\uDDE9 \uC2A4\uB3C4\uCFE0 \uB9AC\uADF8 - $label $emoji');

    // Variant line (only for non-standard)
    if (variant != 'standard') {
      final variantName = _variantNames[variant] ?? variant;
      lines.add('\uBCC0\uD615: $variantName');
    }

    // Mode line (only for time attack)
    if (mode == 'timeAttack') {
      lines.add('\u26A1 \uD0C0\uC784\uC5B4\uD0DD');
    }

    // Stats line
    final timeStr = _formatTime(timeSeconds);
    lines.add('\u23F1\uFE0F $timeStr | \uC2E4\uC218 $mistakes');

    lines.add('');

    // Generate emoji grid
    for (int r = 0; r < boardSize; r++) {
      final row = StringBuffer();
      for (int c = 0; c < boardSize; c++) {
        row.write(givenGrid[r][c] ? '\uD83D\uDFE9' : '\u2B1B');
      }
      lines.add(row.toString());
    }

    return lines.join('\n');
  }

  /// Share result text via OS share sheet or clipboard fallback.
  ///
  /// Returns [ShareResultType] indicating the outcome.
  Future<ShareResultType> shareResult(String text) async {
    try {
      await Share.share(text);
      return ShareResultType.shared;
    } catch (_) {
      // Share API not available — fall through to clipboard
    }

    // Clipboard fallback
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return ShareResultType.copied;
    } catch (_) {
      return ShareResultType.failed;
    }
  }

  // -----------------------------------------------------------------------
  // Helpers
  // -----------------------------------------------------------------------

  /// Format seconds as "M:SS".
  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
