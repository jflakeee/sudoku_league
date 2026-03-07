/// Game Notifier — Central Game State Management
///
/// Combines UI state ([GameState]) and authoritative board data ([Board])
/// into a single StateNotifier. All game mutations flow through this class,
/// mirroring the web app's Board + InputHandler + Notes + History logic.
///
/// Responsibilities:
///   - New game generation (via PuzzleIsolate)
///   - Save / load game
///   - Cell selection, digit input, note toggle, marking, erase, undo
///   - Hint delivery
///   - Auto-notes generation
///   - Score & mistake tracking
///   - Game completion detection
///   - Pause / resume coordination with the timer

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../constants/game_constants.dart';
import '../engine/puzzle_isolate.dart';
import '../engine/scorer.dart';
import '../engine/solver.dart' show getCandidates;
import '../engine/validator.dart';
import '../engine/variant_rules.dart';
import '../models/board.dart';
import '../models/cage.dart';
import '../models/cell.dart';
import '../models/game_record.dart';
import '../models/game_state.dart';
import '../models/hint_explanation.dart';
import '../models/history_entry.dart';
import '../models/notes.dart';
import '../services/hint_explanation_service.dart';
import '../services/hint_service.dart';
import 'settings_notifier.dart';
import 'stats_notifier.dart';
import 'storage_provider.dart';
import 'timer_notifier.dart';

// ---------------------------------------------------------------------------
// Combined state exposed by the notifier
// ---------------------------------------------------------------------------

/// The full game snapshot combining UI state and board data.
class FullGameState {
  /// UI-layer transient state (selection, input mode, pause, etc.).
  final GameState uiState;

  /// Authoritative puzzle data (cells, solution, notes, history, score, ...).
  final Board board;

  /// Currently active marking color index (1-8).
  final int activeMarkingColor;

  /// The explanation for the last hint used (null if no hint used yet).
  final HintExplanation? lastHintExplanation;

  const FullGameState({
    required this.uiState,
    required this.board,
    this.activeMarkingColor = 1,
    this.lastHintExplanation,
  });

  FullGameState copyWith({
    GameState? uiState,
    Board? board,
    int? activeMarkingColor,
    HintExplanation? lastHintExplanation,
    bool clearLastHintExplanation = false,
  }) {
    return FullGameState(
      uiState: uiState ?? this.uiState,
      board: board ?? this.board,
      activeMarkingColor: activeMarkingColor ?? this.activeMarkingColor,
      lastHintExplanation: clearLastHintExplanation
          ? null
          : (lastHintExplanation ?? this.lastHintExplanation),
    );
  }

  /// Convenience: whether the game board has been initialized with a puzzle.
  bool get hasGame =>
      board.solution.any((row) => row.any((cell) => cell != 0));

  @override
  String toString() =>
      'FullGameState(ui=$uiState, board=$board, '
      'marking=$activeMarkingColor, '
      'hintExplanation=${lastHintExplanation != null})';
}

// ---------------------------------------------------------------------------
// Game Notifier
// ---------------------------------------------------------------------------

/// StateNotifier that drives all game logic.
///
/// Holds a [FullGameState] combining the transient [GameState] and the
/// persistent [Board]. Coordinates with [TimerNotifier], [StatsNotifier],
/// and [StorageService] via Riverpod refs.
class GameNotifier extends StateNotifier<FullGameState> {
  final Ref _ref;

  /// UUID generator for game records.
  static const _uuid = Uuid();

  /// Auto-save timer handle.
  Timer? _autoSaveTimer;

  GameNotifier(this._ref)
      : super(FullGameState(
          uiState: GameState.initial(),
          board: Board(),
        ));

  // =========================================================================
  // Accessors (shortcuts)
  // =========================================================================

  GameState get _ui => state.uiState;
  Board get _board => state.board;
  TimerNotifier get _timer => _ref.read(timerProvider.notifier);
  StorageService get _storage => _ref.read(storageServiceProvider);

  // =========================================================================
  // New Game
  // =========================================================================

  /// Generate and start a new game.
  ///
  /// Runs puzzle generation in a background isolate so the UI stays
  /// responsive. Updates [GameState.isGenerating] for the loading overlay.
  Future<void> newGame({
    required String difficulty,
    int boardSize = 9,
    String variant = 'standard',
    String mode = 'classic',
  }) async {
    // Signal generation in progress
    state = state.copyWith(
      uiState: GameState.initial().copyWith(isGenerating: true),
    );

    try {
      // Generate puzzle in isolate
      final result = await PuzzleIsolate.generate(
        boardSize: boardSize,
        difficulty: difficulty,
        variant: variant,
      );

      // Build given mask
      final given = result.puzzle
          .map((row) => row.map((cell) => cell != 0).toList())
          .toList();

      // Convert cages if present
      List<Cage>? cages;
      if (result.cages != null) {
        cages = result.cages;
      }

      // Store initial puzzle snapshot
      final initialPuzzle =
          result.puzzle.map((row) => List<int>.from(row)).toList();

      final newBoard = Board(
        boardSize: boardSize,
        cells: result.puzzle,
        solution: result.solution,
        given: given,
        initialPuzzle: initialPuzzle,
        difficulty: difficulty,
        variant: variant,
        mode: mode,
        score: 0,
        mistakes: 0,
        hints: kDefaultHints,
        elapsedSeconds: 0,
        gameOver: false,
        notes: Notes(boardSize: boardSize, variant: variant),
        history: const [],
        evenOddMap: result.evenOddMap,
        cages: cages,
      );

      state = FullGameState(
        uiState: GameState.initial().copyWith(
          isGenerating: false,
          numberFirst: _ref.read(settingsProvider).numberFirst,
        ),
        board: newBoard,
      );

      // Record game start in stats
      _ref.read(statsProvider.notifier).recordGameStarted(
            difficulty: difficulty,
            mode: mode,
          );

      // Start the timer
      _timer.reset();
      _timer.start();

      // Start auto-save
      _startAutoSave();
    } catch (e) {
      // Generation failed — reset generating flag
      state = state.copyWith(
        uiState: _ui.copyWith(isGenerating: false),
      );
      rethrow;
    }
  }

  // =========================================================================
  // Load Saved Game
  // =========================================================================

  /// Load a previously saved game from storage.
  ///
  /// Returns `true` if a saved game was found and loaded.
  bool loadSavedGame() {
    final savedBoard = _storage.loadGame();
    if (savedBoard == null) return false;

    state = FullGameState(
      uiState: GameState.initial().copyWith(
        numberFirst: _ref.read(settingsProvider).numberFirst,
      ),
      board: savedBoard,
    );

    // Restore timer
    _timer.reset();
    _timer.setElapsed(savedBoard.elapsedSeconds);
    // Don't auto-start; the game screen will call resume().

    _startAutoSave();
    return true;
  }

  // =========================================================================
  // Cell Selection
  // =========================================================================

  /// Select a cell on the board.
  void selectCell(int row, int col) {
    if (_ui.isPaused || _ui.isComplete || _ui.isGameOver) return;

    final value = _board.getCellValue(row, col);
    final highlighted = value > 0 ? value : null;

    // In number-first mode with a pre-selected number, auto-input.
    if (_ui.numberFirst && _ui.preSelectedNumber != null) {
      // Select then input
      state = state.copyWith(
        uiState: _ui.copyWith(
          selectedCell: CellPosition(row, col),
          highlightedNumber: highlighted,
          conflicts: const [],
          clearScoreAnimation: true,
        ),
      );
      inputNumber(_ui.preSelectedNumber!);
      return;
    }

    state = state.copyWith(
      uiState: _ui.copyWith(
        selectedCell: CellPosition(row, col),
        highlightedNumber: highlighted,
        conflicts: const [],
        clearScoreAnimation: true,
      ),
    );
  }

  // =========================================================================
  // Number Input
  // =========================================================================

  /// Input a digit on the selected cell.
  ///
  /// In note mode: toggles a pencil-mark.
  /// In marking mode: applies the active marking color.
  /// In digit mode: places the value, validates, updates score/mistakes.
  void inputNumber(int num) {
    if (!_ui.hasSelection) return;
    if (_board.gameOver) return;
    if (_ui.isPaused) return;

    final pos = _ui.selectedCell!;
    final row = pos.row;
    final col = pos.col;

    // Cannot modify given cells
    if (_board.isGiven(row, col)) return;

    // Marking mode — apply color
    if (_ui.isMarkingMode) {
      _applyMarking(row, col);
      return;
    }

    // Note mode — toggle pencil mark
    if (_ui.isNoteMode) {
      _handleNoteInput(row, col, num);
      return;
    }

    // Number-first mode — store pre-selection if no cell selected yet
    if (_ui.numberFirst && _ui.selectedCell == null) {
      state = state.copyWith(
        uiState: _ui.copyWith(preSelectedNumber: num),
      );
      return;
    }

    // Digit mode — place value
    _handleValueInput(row, col, num);
  }

  /// In number-first mode, pre-select a digit on the number pad.
  void preSelectNumber(int num) {
    if (!_ui.numberFirst) return;
    state = state.copyWith(
      uiState: _ui.copyWith(preSelectedNumber: num),
    );
  }

  // =========================================================================
  // Note / Marking / Erase Toggles
  // =========================================================================

  /// Toggle pencil-mark (note) mode.
  void toggleNote() {
    if (_ui.isNoteMode) {
      state = state.copyWith(
        uiState: _ui.copyWith(inputMode: InputMode.digit),
      );
    } else {
      state = state.copyWith(
        uiState: _ui.copyWith(inputMode: InputMode.note),
      );
    }
  }

  /// Toggle cell color marking mode.
  void toggleMarking() {
    if (_ui.isMarkingMode) {
      state = state.copyWith(
        uiState: _ui.copyWith(inputMode: InputMode.digit),
      );
    } else {
      state = state.copyWith(
        uiState: _ui.copyWith(inputMode: InputMode.marking),
      );
    }
  }

  /// Set the active marking color index (1-8, or 0 for eraser).
  void setMarkingColor(int colorIndex) {
    state = state.copyWith(activeMarkingColor: colorIndex);
  }

  /// Erase the selected cell's value and notes.
  void erase() {
    if (!_ui.hasSelection) return;
    if (_board.gameOver || _ui.isPaused) return;

    final pos = _ui.selectedCell!;
    final row = pos.row;
    final col = pos.col;

    if (_board.isGiven(row, col)) return;

    final prevValue = _board.getCellValue(row, col);
    final prevNotes = List<int>.from(_board.notes.get(row, col));

    if (prevValue == 0 && prevNotes.isEmpty) return;

    // Record undo entry
    final history = List<HistoryEntry>.from(_board.history)
      ..add(HistoryEntry(
        type: ActionType.erase,
        row: row,
        col: col,
        prevValue: prevValue,
        newValue: 0,
        prevNotes: prevNotes,
        newNotes: const [],
      ));

    // Update cells
    final newCells = _deepCopyCells(_board.cells);
    newCells[row][col] = 0;

    // Clear notes on this cell
    final newNotes = _board.notes.clearCell(row, col);

    state = state.copyWith(
      board: _board.copyWith(
        cells: newCells,
        notes: newNotes,
        history: history,
      ),
      uiState: _ui.copyWith(
        conflicts: const [],
        clearHighlightedNumber: true,
      ),
    );
  }

  // =========================================================================
  // Undo
  // =========================================================================

  /// Undo the last action.
  void undo() {
    if (!_board.canUndo) return;
    if (_board.gameOver || _ui.isPaused) return;

    final historyStack = List<HistoryEntry>.from(_board.history);
    final action = historyStack.removeLast();

    final row = action.row;
    final col = action.col;

    // Restore cell value
    final newCells = _deepCopyCells(_board.cells);
    newCells[row][col] = action.prevValue;

    // Restore notes
    Notes newNotes;
    if (action.prevNotes.isNotEmpty) {
      newNotes = _board.notes.clearCell(row, col);
      newNotes = newNotes.setNotes(row, col, action.prevNotes);
    } else {
      newNotes = _board.notes.clearCell(row, col);
    }

    final highlighted =
        action.prevValue > 0 ? action.prevValue : null;

    state = state.copyWith(
      board: _board.copyWith(
        cells: newCells,
        notes: newNotes,
        history: historyStack,
      ),
      uiState: _ui.copyWith(
        selectedCell: CellPosition(row, col),
        highlightedNumber: highlighted,
        conflicts: const [],
        clearScoreAnimation: true,
        clearHighlightedNumber: highlighted == null,
      ),
    );
  }

  // =========================================================================
  // Hint
  // =========================================================================

  /// Use a hint: find an empty cell and reveal its solution value.
  ///
  /// Uses HintService to find the best hint with educational strategy,
  /// then generates a HintExplanation for the UI to display.
  void hint() {
    if (_board.gameOver || _ui.isPaused) return;
    if (_board.hints <= 0) return;

    // Use HintService for smart hint finding
    const hintService = HintService();
    final settings = _ref.read(settingsProvider);
    final hintResult = hintService.findBestHint(
      board: _board.cells,
      solution: _board.solution,
      boardSize: _board.boardSize,
      variant: _board.variant,
      useSmartHints: settings.smartHints,
    );
    if (hintResult == null) return;

    // Generate educational explanation
    const explanationService = HintExplanationService();
    final explanation = explanationService.generateExplanation(
      hintResult,
      _board,
    );

    final row = hintResult.row;
    final col = hintResult.col;
    final value = hintResult.value;

    final prevValue = _board.getCellValue(row, col);
    final prevNotes = List<int>.from(_board.notes.get(row, col));

    // Record as undo-able input
    final history = List<HistoryEntry>.from(_board.history)
      ..add(HistoryEntry(
        type: ActionType.input,
        row: row,
        col: col,
        prevValue: prevValue,
        newValue: value,
        prevNotes: prevNotes,
        newNotes: const [],
      ));

    // Place the value
    final newCells = _deepCopyCells(_board.cells);
    newCells[row][col] = value;

    // Clear notes on this cell and remove from related
    var newNotes = _board.notes.clearCell(row, col);
    newNotes = newNotes.removeFromRelated(row, col, value);

    // Check completion
    final complete = isBoardComplete(
      newCells,
      _board.solution,
      boardSize: _board.boardSize,
    );

    var newBoard = _board.copyWith(
      cells: newCells,
      notes: newNotes,
      history: history,
      hints: _board.hints - 1,
      gameOver: complete ? true : null,
    );

    if (complete) {
      // Add completion bonus
      final bonus = calculateCompletionBonus(
        _board.difficulty,
        _board.mistakes,
        _ref.read(timerProvider).elapsedSeconds,
      );
      newBoard = newBoard.copyWith(score: newBoard.score + bonus);
      _timer.pause();
    }

    state = state.copyWith(
      board: newBoard,
      lastHintExplanation: explanation,
      uiState: _ui.copyWith(
        selectedCell: CellPosition(row, col),
        highlightedNumber: value,
        isComplete: complete,
        conflicts: const [],
      ),
    );

    if (complete) {
      _onGameComplete();
    }
  }

  /// Clear the last hint explanation (call after the bottom sheet is shown).
  void clearHintExplanation() {
    state = state.copyWith(clearLastHintExplanation: true);
  }

  // =========================================================================
  // Auto Notes
  // =========================================================================

  /// Fill all empty cells with candidate notes based on current board state.
  void autoNotes() {
    if (_board.gameOver || _ui.isPaused) return;

    final getExtra = VariantRegistry.getExtraCells;
    var newNotes = _board.notes;

    for (int r = 0; r < _board.boardSize; r++) {
      for (int c = 0; c < _board.boardSize; c++) {
        if (_board.cells[r][c] == 0) {
          final candidates = getCandidates(
            _board.cells,
            r,
            c,
            boardSize: _board.boardSize,
            variant: _board.variant,
            getExtraCells: getExtra,
          );
          newNotes = newNotes.setNotes(r, c, candidates.toList()..sort());
        }
      }
    }

    state = state.copyWith(
      board: _board.copyWith(notes: newNotes),
    );
  }

  // =========================================================================
  // Pause / Resume
  // =========================================================================

  /// Pause the game (hide board, stop timer).
  void pause() {
    if (_ui.isPaused || _ui.isComplete || _ui.isGameOver) return;
    _timer.pause();
    state = state.copyWith(
      uiState: _ui.copyWith(isPaused: true),
      board: _board.copyWith(
        elapsedSeconds: _ref.read(timerProvider).elapsedSeconds,
      ),
    );
  }

  /// Resume the game.
  void resume() {
    if (!_ui.isPaused) return;
    _timer.start();
    state = state.copyWith(
      uiState: _ui.copyWith(isPaused: false),
    );
  }

  // =========================================================================
  // Save Game
  // =========================================================================

  /// Persist the current game state to storage.
  Future<void> saveGame() async {
    if (!state.hasGame) return;

    // Sync timer value before saving
    final elapsed = _ref.read(timerProvider).elapsedSeconds;
    final boardToSave = _board.copyWith(elapsedSeconds: elapsed);

    await _storage.saveGame(boardToSave);
  }

  // =========================================================================
  // Private: Input Handlers
  // =========================================================================

  void _handleNoteInput(int row, int col, int num) {
    // Notes only on empty cells
    if (!_board.isEmpty(row, col)) return;

    final prevNotes = List<int>.from(_board.notes.get(row, col));
    final newNotes = _board.notes.toggle(row, col, num);
    final afterNotes = List<int>.from(newNotes.get(row, col));

    // Record for undo
    final history = List<HistoryEntry>.from(_board.history)
      ..add(HistoryEntry(
        type: ActionType.note,
        row: row,
        col: col,
        prevValue: 0,
        newValue: 0,
        prevNotes: prevNotes,
        newNotes: afterNotes,
      ));

    state = state.copyWith(
      board: _board.copyWith(notes: newNotes, history: history),
    );
  }

  void _handleValueInput(int row, int col, int num) {
    final prevValue = _board.getCellValue(row, col);
    final prevNotes = List<int>.from(_board.notes.get(row, col));

    // Record undo entry
    final history = List<HistoryEntry>.from(_board.history)
      ..add(HistoryEntry(
        type: ActionType.input,
        row: row,
        col: col,
        prevValue: prevValue,
        newValue: num,
        prevNotes: prevNotes,
        newNotes: const [],
      ));

    // Place the value
    final newCells = _deepCopyCells(_board.cells);
    newCells[row][col] = num;

    // Clear notes on this cell
    var newNotes = _board.notes.clearCell(row, col);

    // Validate against solution
    final validation = validateMove(
      newCells,
      _board.solution,
      row,
      col,
      num,
      boardSize: _board.boardSize,
    );

    // Check conflicts for visual feedback
    final getExtra = VariantRegistry.getExtraCells;
    final conflicts = checkConflicts(
      newCells,
      row,
      col,
      num,
      boardSize: _board.boardSize,
      variant: _board.variant,
      getExtraCells: getExtra,
    );

    int scoreEarned = 0;
    int newMistakes = _board.mistakes;
    bool isGameOver = _board.gameOver;

    if (validation.valid) {
      // Auto-clear placed digit from related notes
      newNotes = newNotes.removeFromRelated(row, col, num);

      // Calculate score
      final hasNotesPrev = prevNotes.isNotEmpty;
      final elapsed = _ref.read(timerProvider).elapsedSeconds;
      scoreEarned = calculateCellScore(
        _board.difficulty,
        hasNotesPrev,
        elapsed,
      );

      // Completion bonus
      if (validation.complete) {
        final bonus = calculateCompletionBonus(
          _board.difficulty,
          _board.mistakes,
          elapsed,
        );
        scoreEarned += bonus;
        isGameOver = true;
        _timer.pause();
      }
    } else {
      // Wrong answer
      newMistakes++;

      // Check mistake limit
      final settings = _ref.read(settingsProvider);
      if (settings.mistakeLimit && newMistakes >= maxMistakes) {
        isGameOver = true;
        _timer.pause();
      }
    }

    final newBoard = _board.copyWith(
      cells: newCells,
      notes: newNotes,
      history: history,
      score: _board.score + scoreEarned,
      mistakes: newMistakes,
      gameOver: isGameOver,
    );

    state = state.copyWith(
      board: newBoard,
      uiState: _ui.copyWith(
        highlightedNumber: num,
        conflicts: conflicts,
        scoreAnimation: scoreEarned > 0 ? scoreEarned : null,
        isComplete: validation.complete,
        isGameOver: isGameOver && !validation.complete,
      ),
    );

    // Handle game complete
    if (validation.complete) {
      _onGameComplete();
    } else if (isGameOver && !validation.valid) {
      _onGameOver();
    }
  }

  void _applyMarking(int row, int col) {
    final colorIndex = state.activeMarkingColor;
    final currentColor = _board.getCellColor(row, col);
    if (currentColor == colorIndex) return;

    // Initialize cellColors if needed
    List<List<int>> cellColors;
    if (_board.cellColors != null) {
      cellColors = _board.cellColors!
          .map((row) => List<int>.from(row))
          .toList();
    } else {
      cellColors = List.generate(
        _board.boardSize,
        (_) => List<int>.filled(_board.boardSize, 0),
      );
    }
    cellColors[row][col] = colorIndex;

    state = state.copyWith(
      board: _board.copyWith(cellColors: cellColors),
    );
  }

  // =========================================================================
  // Private: Game Completion
  // =========================================================================

  void _onGameComplete() {
    _cancelAutoSave();
    _storage.deleteSavedGame();

    final elapsed = _ref.read(timerProvider).elapsedSeconds;

    // Update stats
    _ref.read(statsProvider.notifier).recordGameWon(
          difficulty: _board.difficulty,
          mode: _board.mode,
          score: _board.score,
          time: elapsed,
          mistakes: _board.mistakes,
        );

    // Add to history
    final record = GameRecord(
      id: _uuid.v4(),
      completedAt: DateTime.now().toUtc().toIso8601String(),
      difficulty: _board.difficulty,
      mode: _board.mode,
      variant: _board.variant,
      boardSize: _board.boardSize,
      score: _board.score,
      mistakes: _board.mistakes,
      time: elapsed,
      won: true,
      puzzle: _board.initialPuzzle,
      solution: _board.solution,
      given: _board.given,
      evenOddMap: _board.evenOddMap,
      cagesData: _board.cages
          ?.map((c) => c.toJson())
          .toList(),
      dailyDate: _board.dailyDate,
    );
    _storage.addHistoryRecord(record);
  }

  void _onGameOver() {
    _cancelAutoSave();
    _storage.deleteSavedGame();

    final elapsed = _ref.read(timerProvider).elapsedSeconds;

    _ref.read(statsProvider.notifier).recordGameLost(
          difficulty: _board.difficulty,
          mode: _board.mode,
          time: elapsed,
        );
  }

  // =========================================================================
  // Private: Auto-save
  // =========================================================================

  void _startAutoSave() {
    _cancelAutoSave();
    _autoSaveTimer = Timer.periodic(
      const Duration(seconds: kAutoSaveInterval),
      (_) => saveGame(),
    );
  }

  void _cancelAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = null;
  }

  // =========================================================================
  // Private: Utility
  // =========================================================================

  /// Deep copy a 2D int grid.
  static List<List<int>> _deepCopyCells(List<List<int>> source) {
    return source.map((row) => List<int>.from(row)).toList();
  }

  // =========================================================================
  // Lifecycle
  // =========================================================================

  @override
  void dispose() {
    _cancelAutoSave();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

/// Provider for the central game notifier.
///
/// Usage:
/// ```dart
/// // Read board state
/// final board = ref.watch(gameNotifierProvider).board;
/// final ui = ref.watch(gameNotifierProvider).uiState;
///
/// // Perform actions
/// ref.read(gameNotifierProvider.notifier).selectCell(3, 5);
/// ref.read(gameNotifierProvider.notifier).inputNumber(7);
/// await ref.read(gameNotifierProvider.notifier).newGame(
///   difficulty: 'normal',
///   boardSize: 9,
///   variant: 'standard',
///   mode: 'classic',
/// );
/// ```
final gameNotifierProvider =
    StateNotifierProvider<GameNotifier, FullGameState>((ref) {
  return GameNotifier(ref);
});
