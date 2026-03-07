/// Relay Mode Notifier
///
/// Manages the relay game mode where players progress through
/// increasing board sizes: 4x4 → 6x6 → 9x9 → 12x12.
/// Each stage must be completed to advance to the next.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/relay_state.dart';
import 'game_notifier.dart';
import 'timer_notifier.dart';

class RelayNotifier extends StateNotifier<RelayState> {
  final Ref _ref;

  RelayNotifier(this._ref) : super(RelayState.inactive());

  /// Start a new relay run.
  Future<void> startRelay({String difficulty = 'normal'}) async {
    state = RelayState.defaultConfig(difficulty: difficulty).copyWith(
      isActive: true,
    );

    // Start the first stage
    await _startCurrentStage();
  }

  /// Called when the current stage's game is completed successfully.
  void onStageComplete({
    required int score,
    required int time,
    required int mistakes,
  }) {
    if (!state.isActive || state.isComplete) return;

    // Update current stage
    final updatedStages = List<RelayStage>.from(state.stages);
    updatedStages[state.currentStageIndex] =
        state.currentStage.copyWith(
      score: score,
      time: time,
      mistakes: mistakes,
      completed: true,
    );

    // Check if all stages done
    final nextIndex = state.currentStageIndex + 1;
    final allDone = nextIndex >= state.stages.length;

    state = state.copyWith(
      stages: updatedStages,
      currentStageIndex: allDone ? state.currentStageIndex : nextIndex,
      isComplete: allDone,
    );
  }

  /// Called when the current stage's game is failed (game over).
  void onStageFailed({
    required int score,
    required int time,
    required int mistakes,
  }) {
    if (!state.isActive) return;

    final updatedStages = List<RelayStage>.from(state.stages);
    updatedStages[state.currentStageIndex] =
        state.currentStage.copyWith(
      score: score,
      time: time,
      mistakes: mistakes,
    );

    state = state.copyWith(
      stages: updatedStages,
      isFailed: true,
      isActive: false,
    );
  }

  /// Advance to the next stage and start the game.
  Future<void> advanceToNextStage() async {
    if (state.isComplete || state.isFailed) return;
    await _startCurrentStage();
  }

  /// Cancel the relay run.
  void cancelRelay() {
    state = RelayState.inactive();
  }

  /// Reset for a new relay attempt.
  void reset() {
    state = RelayState.inactive();
  }

  Future<void> _startCurrentStage() async {
    final stage = state.currentStage;
    final gameNotifier = _ref.read(gameNotifierProvider.notifier);

    await gameNotifier.newGame(
      difficulty: stage.difficulty,
      boardSize: stage.boardSize,
      variant: 'standard',
      mode: 'classic',
    );
  }
}

/// Provider for relay mode state.
final relayProvider = StateNotifierProvider<RelayNotifier, RelayState>((ref) {
  return RelayNotifier(ref);
});
