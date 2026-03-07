/// Central game state model.
///
/// Mirrors the web app's Board class — holds the authoritative puzzle state:
/// board grid, solution, given flags, notes, history stack, timer, score,
/// mistakes, hints, and variant-specific data (cages, evenOddMap).
///
/// This is a pure data model; game logic (validation, scoring) lives in
/// separate service classes.

import 'block_size.dart';
import 'cage.dart';
import 'history_entry.dart';
import 'notes.dart';
import 'puzzle_data.dart';

/// Maximum mistakes before game-over (when mistake limit is enabled).
const int maxMistakes = 3;

/// Default number of hints available per game.
const int defaultHints = 3;

/// The core game board state.
class Board with PuzzleDataMixin {
  /// Board dimension (4, 6, 9, 12, 16).
  final int boardSize;

  /// Block dimensions derived from [boardSize].
  final BlockSize blockSize;

  /// Current player board (0 = empty, 1..N = digit).
  final List<List<int>> cells;

  /// Complete solution.
  final List<List<int>> solution;

  /// True for pre-filled (immutable) cells.
  final List<List<bool>> given;

  /// Snapshot of the initial puzzle before any player input.
  final List<List<int>>? initialPuzzle;

  /// Difficulty key ('easy', 'normal', 'hard', 'expert', 'master').
  final String difficulty;

  /// Game variant ('standard', 'diagonal', 'even-odd', 'windoku',
  /// 'killer', 'anti-knight', 'anti-king').
  final String variant;

  /// Game mode ('classic', 'timeAttack').
  final String mode;

  /// Accumulated score.
  final int score;

  /// Number of mistakes made so far.
  final int mistakes;

  /// Remaining hint uses.
  final int hints;

  /// Elapsed game time in seconds.
  final int elapsedSeconds;

  /// Whether the game is over (completed or max mistakes reached).
  final bool gameOver;

  /// ISO date string for daily-challenge puzzles (null otherwise).
  final String? dailyDate;

  /// Pencil-mark notes.
  final Notes notes;

  /// Undo history stack.
  final List<HistoryEntry> history;

  /// Cell color markings (null if no colors set).
  /// When non-null: cellColors[row][col] = 0 (none) or 1-6 (color index).
  final List<List<int>>? cellColors;

  /// Even/Odd constraint map for even-odd variant.
  /// 0=none, 1=odd, 2=even. Null for non-even-odd variants.
  final List<List<int>>? evenOddMap;

  /// Killer cages. Null for non-killer variants.
  final List<Cage>? cages;

  Board({
    this.boardSize = 9,
    BlockSize? blockSize,
    List<List<int>>? cells,
    List<List<int>>? solution,
    List<List<bool>>? given,
    this.initialPuzzle,
    this.difficulty = 'easy',
    this.variant = 'standard',
    this.mode = 'classic',
    this.score = 0,
    this.mistakes = 0,
    this.hints = defaultHints,
    this.elapsedSeconds = 0,
    this.gameOver = false,
    this.dailyDate,
    Notes? notes,
    List<HistoryEntry>? history,
    this.cellColors,
    this.evenOddMap,
    this.cages,
  })  : blockSize = blockSize ?? BlockSize.fromBoardSize(boardSize),
        cells = cells ?? _emptyGrid(boardSize),
        solution = solution ?? _emptyGrid(boardSize),
        given = given ?? _emptyBoolGrid(boardSize),
        notes = notes ?? Notes(boardSize: boardSize),
        history = history ?? const [];

  // ---------------------------------------------------------------------------
  // PuzzleData interface
  // ---------------------------------------------------------------------------

  @override
  List<List<int>> get puzzleBoard => cells;
  @override
  List<List<int>> get puzzleSolution => solution;
  @override
  List<List<bool>> get puzzleGiven => given;
  @override
  int get puzzleBoardSize => boardSize;
  @override
  String get puzzleDifficulty => difficulty;
  @override
  String get puzzleVariant => variant;
  @override
  List<List<int>>? get puzzleEvenOddMap => evenOddMap;
  @override
  List<Cage>? get puzzleCages => cages;

  // ---------------------------------------------------------------------------
  // Convenience accessors
  // ---------------------------------------------------------------------------

  /// Get the value of a cell (0 = empty).
  int getCellValue(int row, int col) => cells[row][col];

  /// Whether a cell is pre-filled.
  bool isGiven(int row, int col) => given[row][col];

  /// Whether a cell is empty.
  bool isEmpty(int row, int col) => cells[row][col] == 0;

  /// Whether the undo stack has entries.
  bool get canUndo => history.isNotEmpty;

  /// Calculate game progress as a percentage (0-100).
  int getProgress() {
    int filled = 0;
    int total = 0;
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (!given[r][c]) {
          total++;
          if (cells[r][c] > 0) filled++;
        }
      }
    }
    return total == 0 ? 100 : ((filled / total) * 100).round();
  }

  /// Count how many times a specific digit appears on the board.
  int getNumberCount(int num) {
    int count = 0;
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (cells[r][c] == num) count++;
      }
    }
    return count;
  }

  /// Get the color marking of a cell (0 if none).
  int getCellColor(int row, int col) {
    if (cellColors == null) return 0;
    return cellColors![row][col];
  }

  // ---------------------------------------------------------------------------
  // copyWith
  // ---------------------------------------------------------------------------

  Board copyWith({
    int? boardSize,
    BlockSize? blockSize,
    List<List<int>>? cells,
    List<List<int>>? solution,
    List<List<bool>>? given,
    List<List<int>>? initialPuzzle,
    String? difficulty,
    String? variant,
    String? mode,
    int? score,
    int? mistakes,
    int? hints,
    int? elapsedSeconds,
    bool? gameOver,
    String? dailyDate,
    Notes? notes,
    List<HistoryEntry>? history,
    List<List<int>>? cellColors,
    List<List<int>>? evenOddMap,
    List<Cage>? cages,
    // Sentinel values to allow setting nullable fields to null
    bool clearDailyDate = false,
    bool clearInitialPuzzle = false,
    bool clearCellColors = false,
    bool clearEvenOddMap = false,
    bool clearCages = false,
  }) {
    return Board(
      boardSize: boardSize ?? this.boardSize,
      blockSize: blockSize ?? this.blockSize,
      cells: cells ?? this.cells,
      solution: solution ?? this.solution,
      given: given ?? this.given,
      initialPuzzle: clearInitialPuzzle
          ? null
          : (initialPuzzle ?? this.initialPuzzle),
      difficulty: difficulty ?? this.difficulty,
      variant: variant ?? this.variant,
      mode: mode ?? this.mode,
      score: score ?? this.score,
      mistakes: mistakes ?? this.mistakes,
      hints: hints ?? this.hints,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      gameOver: gameOver ?? this.gameOver,
      dailyDate: clearDailyDate ? null : (dailyDate ?? this.dailyDate),
      notes: notes ?? this.notes,
      history: history ?? this.history,
      cellColors:
          clearCellColors ? null : (cellColors ?? this.cellColors),
      evenOddMap:
          clearEvenOddMap ? null : (evenOddMap ?? this.evenOddMap),
      cages: clearCages ? null : (cages ?? this.cages),
    );
  }

  // ---------------------------------------------------------------------------
  // Serialisation — matches web app's getState() / loadState() shape
  // ---------------------------------------------------------------------------

  Map<String, dynamic> toJson() => {
        'board': cells.map((r) => List<int>.from(r)).toList(),
        'solution': solution.map((r) => List<int>.from(r)).toList(),
        'given': given.map((r) => List<bool>.from(r)).toList(),
        'initialPuzzle': initialPuzzle?.map((r) => List<int>.from(r)).toList(),
        'difficulty': difficulty,
        'variant': variant,
        'mode': mode,
        'score': score,
        'mistakes': mistakes,
        'maxMistakes': maxMistakes,
        'hints': hints,
        'time': elapsedSeconds,
        'gameOver': gameOver,
        'dailyDate': dailyDate,
        'boardSize': boardSize,
        'notes': notes.toJson(),
        'history': history.map((e) => e.toJson()).toList(),
        if (cellColors != null)
          'cellColors': cellColors!.map((r) => List<int>.from(r)).toList(),
        if (evenOddMap != null)
          'evenOddMap': evenOddMap!.map((r) => List<int>.from(r)).toList(),
        if (cages != null) 'cages': cages!.map((c) => c.toJson()).toList(),
      };

  factory Board.fromJson(Map<String, dynamic> json) {
    final boardSize = json['boardSize'] as int? ?? 9;
    final bs = BlockSize.fromBoardSize(boardSize);
    final variant = json['variant'] as String? ?? 'standard';

    return Board(
      boardSize: boardSize,
      blockSize: bs,
      cells: json['board'] != null
          ? (json['board'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<int>())
              .toList()
          : null,
      solution: json['solution'] != null
          ? (json['solution'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<int>())
              .toList()
          : null,
      given: json['given'] != null
          ? (json['given'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<bool>())
              .toList()
          : null,
      initialPuzzle: json['initialPuzzle'] != null
          ? (json['initialPuzzle'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<int>())
              .toList()
          : null,
      difficulty: json['difficulty'] as String? ?? 'easy',
      variant: variant,
      mode: json['mode'] as String? ?? 'classic',
      score: json['score'] as int? ?? 0,
      mistakes: json['mistakes'] as int? ?? 0,
      hints: json['hints'] as int? ?? defaultHints,
      elapsedSeconds: json['time'] as int? ?? 0,
      gameOver: json['gameOver'] as bool? ?? false,
      dailyDate: json['dailyDate'] as String?,
      notes: json['notes'] != null
          ? Notes.fromJson(
              json['notes'] as List<dynamic>,
              boardSize: boardSize,
              blockSize: bs,
              variant: variant,
            )
          : null,
      history: json['history'] != null
          ? (json['history'] as List<dynamic>)
              .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
      cellColors: json['cellColors'] != null
          ? (json['cellColors'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<int>())
              .toList()
          : null,
      evenOddMap: json['evenOddMap'] != null
          ? (json['evenOddMap'] as List<dynamic>)
              .map((r) => (r as List<dynamic>).cast<int>())
              .toList()
          : null,
      cages: json['cages'] != null
          ? (json['cages'] as List<dynamic>)
              .map((c) => Cage.fromJson(c as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static List<List<int>> _emptyGrid(int size) {
    return List.generate(size, (_) => List.filled(size, 0));
  }

  static List<List<bool>> _emptyBoolGrid(int size) {
    return List.generate(size, (_) => List.filled(size, false));
  }

  @override
  String toString() =>
      'Board(${boardSize}x$boardSize, $difficulty, $variant, $mode, '
      'score=$score, mistakes=$mistakes, gameOver=$gameOver)';
}
