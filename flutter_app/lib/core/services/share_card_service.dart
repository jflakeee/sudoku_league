/// Share Card Service (P2-05)
///
/// Generates a visual share card image from game results.
/// The card includes score, time, difficulty, variant info rendered
/// on a branded canvas, exportable as PNG for social sharing.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../constants/game_constants.dart';

/// Data needed to render a share card.
class ShareCardData {
  final int score;
  final int time;
  final int mistakes;
  final String difficulty;
  final String variant;
  final int boardSize;
  final bool won;
  final String? playerName;

  const ShareCardData({
    required this.score,
    required this.time,
    required this.mistakes,
    required this.difficulty,
    required this.variant,
    required this.boardSize,
    required this.won,
    this.playerName,
  });

  String get difficultyLabel => kDifficultyLabels[difficulty] ?? difficulty;
  String get variantLabel => kVariantLabels[variant] ?? variant;

  String get formattedTime {
    final m = time ~/ 60;
    final s = time % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

/// Service to generate share card images.
class ShareCardService {
  const ShareCardService();

  /// Generate a share card PNG image from game results.
  ///
  /// Returns raw PNG bytes suitable for sharing via share_plus.
  Future<Uint8List?> generateShareCard(ShareCardData data) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    const width = 600.0;
    const height = 400.0;

    // Background gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1A237E), Color(0xFF4A148C)],
      ).createShader(const Rect.fromLTWH(0, 0, width, height));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, width, height),
        const Radius.circular(24),
      ),
      bgPaint,
    );

    // Title
    _drawText(canvas, 'Sudoku League', 24, FontWeight.bold, Colors.white,
        const Offset(width / 2, 40), true);

    // Result icon
    final resultText = data.won ? '🎉' : '💪';
    _drawText(canvas, resultText, 48, FontWeight.normal, Colors.white,
        const Offset(width / 2, 100), true);

    // Score
    _drawText(canvas, '${data.score}점', 36, FontWeight.bold, Colors.amber,
        const Offset(width / 2, 170), true);

    // Stats row
    final statsY = 230.0;
    _drawStatBox(canvas, '시간', data.formattedTime, width * 0.2, statsY);
    _drawStatBox(canvas, '실수', '${data.mistakes}', width * 0.5, statsY);
    _drawStatBox(
        canvas, '크기', '${data.boardSize}x${data.boardSize}', width * 0.8, statsY);

    // Difficulty and variant
    _drawText(
      canvas,
      '${data.difficultyLabel}${data.variant != 'standard' ? ' · ${data.variantLabel}' : ''}',
      16,
      FontWeight.w500,
      Colors.white70,
      const Offset(width / 2, 310),
      true,
    );

    // Footer
    _drawText(canvas, '#SudokuLeague', 14, FontWeight.normal,
        Colors.white54, const Offset(width / 2, 360), true);

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return byteData?.buffer.asUint8List();
  }

  void _drawText(Canvas canvas, String text, double fontSize,
      FontWeight fontWeight, Color color, Offset center, bool centered) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    final offset = centered
        ? Offset(center.dx - textPainter.width / 2, center.dy)
        : center;
    textPainter.paint(canvas, offset);
  }

  void _drawStatBox(
      Canvas canvas, String label, String value, double cx, double cy) {
    // Box background
    final boxPaint = Paint()..color = Colors.white.withOpacity(0.15);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + 20), width: 120, height: 60),
        const Radius.circular(12),
      ),
      boxPaint,
    );

    _drawText(canvas, label, 12, FontWeight.normal, Colors.white60,
        Offset(cx, cy), true);
    _drawText(canvas, value, 20, FontWeight.bold, Colors.white,
        Offset(cx, cy + 20), true);
  }
}
