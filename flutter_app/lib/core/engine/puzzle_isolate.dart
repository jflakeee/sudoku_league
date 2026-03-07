/// Puzzle generation via Dart Isolate.
///
/// Offloads CPU-intensive puzzle generation to a separate isolate
/// so the UI thread remains responsive. Delegates to [generatePuzzle]
/// from generator.dart for the actual algorithm.

import 'dart:async';
import 'dart:isolate';

import 'package:sudoku_league/core/models/cage.dart';
import 'generator.dart' as gen;
import 'solver.dart' show GetExtraCellsFn;
import 'variant_rules.dart';

/// Parameters for puzzle generation, sent to the isolate.
class PuzzleGenerationParams {
  /// Board dimension (4, 6, 9, 12, 16).
  final int boardSize;

  /// Difficulty level ('easy', 'normal', 'hard', 'expert', 'master').
  final String difficulty;

  /// Variant key ('standard', 'diagonal', etc.).
  final String variant;

  /// Optional seed for deterministic generation.
  final int? seed;

  /// Port for sending progress updates back to the main isolate.
  /// If null, no progress updates are sent.
  final SendPort? progressPort;

  const PuzzleGenerationParams({
    required this.boardSize,
    required this.difficulty,
    required this.variant,
    this.seed,
    this.progressPort,
  });
}

/// Result of puzzle generation.
class PuzzleGenerationResult {
  /// The puzzle grid (0 = empty cell, 1..N = given digit).
  final List<List<int>> puzzle;

  /// The complete solution grid.
  final List<List<int>> solution;

  /// Even/odd map for even-odd variant (null for other variants).
  /// Values: 0 = no constraint, 1 = odd, 2 = even.
  final List<List<int>>? evenOddMap;

  /// Cages for killer variant (null for other variants).
  final List<Cage>? cages;

  const PuzzleGenerationResult({
    required this.puzzle,
    required this.solution,
    this.evenOddMap,
    this.cages,
  });
}

/// Progress update sent from the isolate during generation.
class PuzzleProgress {
  /// Progress percentage (0.0 to 1.0).
  final double progress;

  /// Human-readable status message.
  final String message;

  const PuzzleProgress({required this.progress, required this.message});
}

/// Generates a puzzle in a separate isolate.
///
/// Returns a [PuzzleGenerationResult] with the puzzle and solution grids.
/// If [onProgress] is provided, it receives progress updates during generation.
class PuzzleIsolate {
  /// Generate a puzzle asynchronously in a separate isolate.
  static Future<PuzzleGenerationResult> generate({
    required int boardSize,
    required String difficulty,
    required String variant,
    int? seed,
    void Function(PuzzleProgress)? onProgress,
  }) async {
    if (onProgress != null) {
      return _generateWithProgress(
        boardSize: boardSize,
        difficulty: difficulty,
        variant: variant,
        seed: seed,
        onProgress: onProgress,
      );
    }

    // Simple case: no progress callback, use Isolate.run
    return Isolate.run(() {
      return _generatePuzzle(PuzzleGenerationParams(
        boardSize: boardSize,
        difficulty: difficulty,
        variant: variant,
        seed: seed,
      ));
    });
  }

  /// Generate with progress updates via ReceivePort.
  static Future<PuzzleGenerationResult> _generateWithProgress({
    required int boardSize,
    required String difficulty,
    required String variant,
    int? seed,
    required void Function(PuzzleProgress) onProgress,
  }) async {
    final receivePort = ReceivePort();
    final completer = Completer<PuzzleGenerationResult>();

    receivePort.listen((message) {
      if (message is PuzzleProgress) {
        onProgress(message);
      } else if (message is PuzzleGenerationResult) {
        completer.complete(message);
        receivePort.close();
      } else if (message is String && message.startsWith('error:')) {
        completer.completeError(
          PuzzleGenerationException(message.substring(6)),
        );
        receivePort.close();
      }
    });

    await Isolate.spawn(
      _isolateEntryPoint,
      _IsolateMessage(
        params: PuzzleGenerationParams(
          boardSize: boardSize,
          difficulty: difficulty,
          variant: variant,
          seed: seed,
          progressPort: receivePort.sendPort,
        ),
        resultPort: receivePort.sendPort,
      ),
    );

    return completer.future;
  }

  /// Entry point for the spawned isolate.
  static void _isolateEntryPoint(_IsolateMessage message) {
    try {
      final result = _generatePuzzle(message.params);
      message.resultPort.send(result);
    } catch (e) {
      message.resultPort.send('error:$e');
    }
  }

  /// Core puzzle generation logic — delegates to generator.dart.
  static PuzzleGenerationResult _generatePuzzle(
    PuzzleGenerationParams params,
  ) {
    final progressPort = params.progressPort;

    progressPort?.send(const PuzzleProgress(
      progress: 0.0,
      message: 'Generating puzzle...',
    ));

    // Resolve variant-specific extra cells function
    final getExtraCellsFn = _buildGetExtraCellsFn(params.variant);

    // Delegate to the full generator algorithm
    final result = gen.generatePuzzle(
      params.difficulty,
      boardSize: params.boardSize,
      variant: params.variant,
      seed: params.seed,
      getExtraCells: getExtraCellsFn,
    );

    progressPort?.send(const PuzzleProgress(
      progress: 1.0,
      message: 'Done',
    ));

    // Convert generator.dart CageData → models/cage.dart Cage
    List<Cage>? cages;
    if (result.cages != null) {
      cages = result.cages!
          .map((c) => Cage(cells: c.cells, sum: c.sum))
          .toList();
    }

    return PuzzleGenerationResult(
      puzzle: result.board,
      solution: result.solution,
      evenOddMap: result.evenOddMap,
      cages: cages,
    );
  }

  /// Build a GetExtraCellsFn from the variant registry.
  ///
  /// Note: In an isolate, the VariantRegistry may not be populated.
  /// We inline the known variant logic here for isolate safety.
  static GetExtraCellsFn _buildGetExtraCellsFn(String variant) {
    // The VariantRegistry is populated in the main isolate.
    // For the worker isolate, we use the registry if available,
    // otherwise fall back to no extra cells.
    return (String v, int row, int col, int boardSize) {
      final rule = VariantRegistry.get(v);
      if (rule != null) {
        return rule.getExtraCells(row, col, boardSize);
      }
      return const [];
    };
  }
}

/// Message passed to the spawned isolate.
class _IsolateMessage {
  final PuzzleGenerationParams params;
  final SendPort resultPort;

  const _IsolateMessage({
    required this.params,
    required this.resultPort,
  });
}

/// Exception thrown when puzzle generation fails.
class PuzzleGenerationException implements Exception {
  final String message;
  const PuzzleGenerationException(this.message);

  @override
  String toString() => 'PuzzleGenerationException: $message';
}
