/// Relay Mode state model.
///
/// Tracks progress through a sequence of increasing board sizes:
/// 4x4 → 6x6 → 9x9 → 12x12. Each stage is a complete game.

class RelayStage {
  final int boardSize;
  final String difficulty;
  final int score;
  final int time;
  final int mistakes;
  final bool completed;

  const RelayStage({
    required this.boardSize,
    required this.difficulty,
    this.score = 0,
    this.time = 0,
    this.mistakes = 0,
    this.completed = false,
  });

  RelayStage copyWith({
    int? score,
    int? time,
    int? mistakes,
    bool? completed,
  }) {
    return RelayStage(
      boardSize: boardSize,
      difficulty: difficulty,
      score: score ?? this.score,
      time: time ?? this.time,
      mistakes: mistakes ?? this.mistakes,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() => {
        'boardSize': boardSize,
        'difficulty': difficulty,
        'score': score,
        'time': time,
        'mistakes': mistakes,
        'completed': completed,
      };

  factory RelayStage.fromJson(Map<String, dynamic> json) {
    return RelayStage(
      boardSize: json['boardSize'] as int,
      difficulty: json['difficulty'] as String,
      score: json['score'] as int? ?? 0,
      time: json['time'] as int? ?? 0,
      mistakes: json['mistakes'] as int? ?? 0,
      completed: json['completed'] as bool? ?? false,
    );
  }
}

class RelayState {
  /// The sequence of stages to complete.
  final List<RelayStage> stages;

  /// Current stage index (0-based).
  final int currentStageIndex;

  /// Whether the entire relay is active.
  final bool isActive;

  /// Whether the relay is complete (all stages done).
  final bool isComplete;

  /// Whether the relay failed (game over on any stage).
  final bool isFailed;

  /// Total accumulated score across all completed stages.
  int get totalScore => stages.fold(0, (sum, s) => sum + s.score);

  /// Total elapsed time across all stages.
  int get totalTime => stages.fold(0, (sum, s) => sum + s.time);

  /// Total mistakes across all stages.
  int get totalMistakes => stages.fold(0, (sum, s) => sum + s.mistakes);

  /// Current stage.
  RelayStage get currentStage => stages[currentStageIndex];

  /// Number of completed stages.
  int get completedStages => stages.where((s) => s.completed).length;

  /// Progress as fraction (0.0 to 1.0).
  double get progress => stages.isEmpty ? 0.0 : completedStages / stages.length;

  const RelayState({
    required this.stages,
    this.currentStageIndex = 0,
    this.isActive = false,
    this.isComplete = false,
    this.isFailed = false,
  });

  /// Default relay configuration: 4x4 → 6x6 → 9x9 → 12x12.
  factory RelayState.defaultConfig({String difficulty = 'normal'}) {
    return RelayState(
      stages: [
        RelayStage(boardSize: 4, difficulty: difficulty),
        RelayStage(boardSize: 6, difficulty: difficulty),
        RelayStage(boardSize: 9, difficulty: difficulty),
        RelayStage(boardSize: 12, difficulty: difficulty),
      ],
    );
  }

  factory RelayState.inactive() => const RelayState(stages: []);

  RelayState copyWith({
    List<RelayStage>? stages,
    int? currentStageIndex,
    bool? isActive,
    bool? isComplete,
    bool? isFailed,
  }) {
    return RelayState(
      stages: stages ?? this.stages,
      currentStageIndex: currentStageIndex ?? this.currentStageIndex,
      isActive: isActive ?? this.isActive,
      isComplete: isComplete ?? this.isComplete,
      isFailed: isFailed ?? this.isFailed,
    );
  }

  Map<String, dynamic> toJson() => {
        'stages': stages.map((s) => s.toJson()).toList(),
        'currentStageIndex': currentStageIndex,
        'isActive': isActive,
        'isComplete': isComplete,
        'isFailed': isFailed,
      };

  factory RelayState.fromJson(Map<String, dynamic> json) {
    return RelayState(
      stages: (json['stages'] as List<dynamic>)
          .map((s) => RelayStage.fromJson(s as Map<String, dynamic>))
          .toList(),
      currentStageIndex: json['currentStageIndex'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? false,
      isComplete: json['isComplete'] as bool? ?? false,
      isFailed: json['isFailed'] as bool? ?? false,
    );
  }
}
