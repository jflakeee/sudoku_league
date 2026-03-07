import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/models/relay_state.dart';

void main() {
  group('RelayStage', () {
    test('creates with default values', () {
      const stage = RelayStage(boardSize: 9, difficulty: 'normal');
      expect(stage.score, 0);
      expect(stage.time, 0);
      expect(stage.mistakes, 0);
      expect(stage.completed, false);
    });

    test('copyWith updates fields', () {
      const stage = RelayStage(boardSize: 9, difficulty: 'normal');
      final updated = stage.copyWith(score: 100, completed: true);
      expect(updated.score, 100);
      expect(updated.completed, true);
      expect(updated.boardSize, 9);
    });

    test('serializes to/from JSON', () {
      const stage = RelayStage(
        boardSize: 9,
        difficulty: 'hard',
        score: 500,
        time: 120,
        mistakes: 1,
        completed: true,
      );
      final json = stage.toJson();
      final restored = RelayStage.fromJson(json);
      expect(restored.boardSize, 9);
      expect(restored.difficulty, 'hard');
      expect(restored.score, 500);
      expect(restored.time, 120);
      expect(restored.mistakes, 1);
      expect(restored.completed, true);
    });
  });

  group('RelayState', () {
    test('defaultConfig creates 4 stages', () {
      final relay = RelayState.defaultConfig();
      expect(relay.stages.length, 4);
      expect(relay.stages[0].boardSize, 4);
      expect(relay.stages[1].boardSize, 6);
      expect(relay.stages[2].boardSize, 9);
      expect(relay.stages[3].boardSize, 12);
    });

    test('defaultConfig uses specified difficulty', () {
      final relay = RelayState.defaultConfig(difficulty: 'hard');
      for (final stage in relay.stages) {
        expect(stage.difficulty, 'hard');
      }
    });

    test('inactive factory creates empty state', () {
      final relay = RelayState.inactive();
      expect(relay.stages, isEmpty);
      expect(relay.isActive, false);
    });

    test('totalScore sums all stages', () {
      final relay = RelayState(
        stages: [
          const RelayStage(boardSize: 4, difficulty: 'easy', score: 100),
          const RelayStage(boardSize: 6, difficulty: 'easy', score: 200),
          const RelayStage(boardSize: 9, difficulty: 'easy', score: 300),
        ],
      );
      expect(relay.totalScore, 600);
    });

    test('totalTime sums all stages', () {
      final relay = RelayState(
        stages: [
          const RelayStage(boardSize: 4, difficulty: 'easy', time: 30),
          const RelayStage(boardSize: 6, difficulty: 'easy', time: 60),
          const RelayStage(boardSize: 9, difficulty: 'easy', time: 120),
        ],
      );
      expect(relay.totalTime, 210);
    });

    test('completedStages counts completed', () {
      final relay = RelayState(
        stages: [
          const RelayStage(
              boardSize: 4, difficulty: 'easy', completed: true),
          const RelayStage(
              boardSize: 6, difficulty: 'easy', completed: true),
          const RelayStage(boardSize: 9, difficulty: 'easy'),
        ],
      );
      expect(relay.completedStages, 2);
    });

    test('progress returns correct fraction', () {
      final relay = RelayState(
        stages: [
          const RelayStage(
              boardSize: 4, difficulty: 'easy', completed: true),
          const RelayStage(boardSize: 6, difficulty: 'easy'),
          const RelayStage(boardSize: 9, difficulty: 'easy'),
          const RelayStage(boardSize: 12, difficulty: 'easy'),
        ],
      );
      expect(relay.progress, 0.25);
    });

    test('serializes to/from JSON', () {
      final relay = RelayState(
        stages: [
          const RelayStage(
              boardSize: 4, difficulty: 'normal', score: 100, completed: true),
          const RelayStage(boardSize: 6, difficulty: 'normal'),
        ],
        currentStageIndex: 1,
        isActive: true,
      );
      final json = relay.toJson();
      final restored = RelayState.fromJson(json);
      expect(restored.stages.length, 2);
      expect(restored.currentStageIndex, 1);
      expect(restored.isActive, true);
      expect(restored.stages[0].completed, true);
      expect(restored.stages[0].score, 100);
    });

    test('copyWith updates fields', () {
      final relay = RelayState.defaultConfig();
      final updated = relay.copyWith(isActive: true, currentStageIndex: 2);
      expect(updated.isActive, true);
      expect(updated.currentStageIndex, 2);
      expect(updated.stages.length, 4);
    });
  });
}
