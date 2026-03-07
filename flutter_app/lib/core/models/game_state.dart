/// UI-layer game state model.
///
/// Holds transient UI state that is NOT part of the persisted board data:
/// selected cell, input mode toggles, pause state, generation progress, etc.

import 'cell.dart';

/// The current input mode.
enum InputMode {
  /// Normal digit entry mode.
  digit,

  /// Pencil-mark (notes) mode.
  note,

  /// Cell color marking mode.
  marking,
}

/// UI-layer game state, separate from the persisted [Board] data.
class GameState {
  /// Currently selected cell position (null if none selected).
  final CellPosition? selectedCell;

  /// Current input mode.
  final InputMode inputMode;

  /// Whether the game is paused (timer stopped, board hidden).
  final bool isPaused;

  /// Whether the puzzle generator is currently running.
  final bool isGenerating;

  /// Whether the complete screen is showing.
  final bool isComplete;

  /// Whether the game-over (max mistakes) screen is showing.
  final bool isGameOver;

  /// Currently highlighted digit (for same-number highlighting).
  final int? highlightedNumber;

  /// List of conflicting cell positions (for error highlighting).
  final List<CellPosition> conflicts;

  /// Score animation value (points just earned, for floating text).
  final int? scoreAnimation;

  /// Whether the "number first" mode is active (select number, then cell).
  final bool numberFirst;

  /// The pre-selected number in number-first mode.
  final int? preSelectedNumber;

  const GameState({
    this.selectedCell,
    this.inputMode = InputMode.digit,
    this.isPaused = false,
    this.isGenerating = false,
    this.isComplete = false,
    this.isGameOver = false,
    this.highlightedNumber,
    this.conflicts = const [],
    this.scoreAnimation,
    this.numberFirst = false,
    this.preSelectedNumber,
  });

  /// Whether note mode is active.
  bool get isNoteMode => inputMode == InputMode.note;

  /// Whether marking mode is active.
  bool get isMarkingMode => inputMode == InputMode.marking;

  /// Whether any cell is currently selected.
  bool get hasSelection => selectedCell != null;

  GameState copyWith({
    CellPosition? selectedCell,
    InputMode? inputMode,
    bool? isPaused,
    bool? isGenerating,
    bool? isComplete,
    bool? isGameOver,
    int? highlightedNumber,
    List<CellPosition>? conflicts,
    int? scoreAnimation,
    bool? numberFirst,
    int? preSelectedNumber,
    // Sentinels for nullable fields
    bool clearSelectedCell = false,
    bool clearHighlightedNumber = false,
    bool clearScoreAnimation = false,
    bool clearPreSelectedNumber = false,
  }) {
    return GameState(
      selectedCell: clearSelectedCell
          ? null
          : (selectedCell ?? this.selectedCell),
      inputMode: inputMode ?? this.inputMode,
      isPaused: isPaused ?? this.isPaused,
      isGenerating: isGenerating ?? this.isGenerating,
      isComplete: isComplete ?? this.isComplete,
      isGameOver: isGameOver ?? this.isGameOver,
      highlightedNumber: clearHighlightedNumber
          ? null
          : (highlightedNumber ?? this.highlightedNumber),
      conflicts: conflicts ?? this.conflicts,
      scoreAnimation: clearScoreAnimation
          ? null
          : (scoreAnimation ?? this.scoreAnimation),
      numberFirst: numberFirst ?? this.numberFirst,
      preSelectedNumber: clearPreSelectedNumber
          ? null
          : (preSelectedNumber ?? this.preSelectedNumber),
    );
  }

  /// Reset to initial state (new game starting).
  factory GameState.initial() => const GameState();

  Map<String, dynamic> toJson() => {
        'selectedCell': selectedCell?.toJson(),
        'inputMode': inputMode.name,
        'isPaused': isPaused,
        'isGenerating': isGenerating,
        'isComplete': isComplete,
        'isGameOver': isGameOver,
        'highlightedNumber': highlightedNumber,
        'conflicts': conflicts.map((c) => c.toJson()).toList(),
        'numberFirst': numberFirst,
        'preSelectedNumber': preSelectedNumber,
      };

  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      selectedCell: json['selectedCell'] != null
          ? CellPosition.fromJson(json['selectedCell'] as Map<String, dynamic>)
          : null,
      inputMode: _parseInputMode(json['inputMode'] as String?),
      isPaused: json['isPaused'] as bool? ?? false,
      isGenerating: json['isGenerating'] as bool? ?? false,
      isComplete: json['isComplete'] as bool? ?? false,
      isGameOver: json['isGameOver'] as bool? ?? false,
      highlightedNumber: json['highlightedNumber'] as int?,
      conflicts: json['conflicts'] != null
          ? (json['conflicts'] as List<dynamic>)
              .map((c) => CellPosition.fromJson(c as Map<String, dynamic>))
              .toList()
          : const [],
      numberFirst: json['numberFirst'] as bool? ?? false,
      preSelectedNumber: json['preSelectedNumber'] as int?,
    );
  }

  static InputMode _parseInputMode(String? value) {
    switch (value) {
      case 'note':
        return InputMode.note;
      case 'marking':
        return InputMode.marking;
      default:
        return InputMode.digit;
    }
  }

  @override
  String toString() =>
      'GameState(selected=$selectedCell, mode=$inputMode, '
      'paused=$isPaused, generating=$isGenerating)';
}
