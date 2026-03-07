/// Cell-level data models for the Sudoku board.
///
/// Provides [CellPosition], [CellState] enum, and [Cell] value object.

/// State of a cell on the board.
enum CellState {
  /// Pre-filled (immutable) cell from the puzzle generator.
  given,

  /// Player-entered value that matches the solution.
  correct,

  /// Player-entered value that does NOT match the solution.
  incorrect,

  /// Cell has no value yet.
  empty,
}

/// Row/column coordinate on the board.
class CellPosition {
  final int row;
  final int col;

  const CellPosition(this.row, this.col);

  CellPosition copyWith({int? row, int? col}) {
    return CellPosition(row ?? this.row, col ?? this.col);
  }

  Map<String, dynamic> toJson() => {'row': row, 'col': col};

  factory CellPosition.fromJson(Map<String, dynamic> json) {
    return CellPosition(
      json['row'] as int,
      json['col'] as int,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CellPosition && row == other.row && col == other.col;

  @override
  int get hashCode => row.hashCode ^ (col.hashCode << 16);

  @override
  String toString() => 'CellPosition($row, $col)';
}

/// A single cell on the Sudoku board.
class Cell {
  /// Current value (0 = empty, 1..N = digit).
  final int value;

  /// The correct solution value for this cell.
  final int solution;

  /// Whether this cell was pre-filled by the generator.
  final bool isGiven;

  /// Pencil-mark candidates (sorted list of digits).
  final List<int> notes;

  /// Color marking index (0 = none, 1-6 = color).
  final int colorIndex;

  /// Even/Odd constraint (0 = none, 1 = odd, 2 = even).
  final int evenOdd;

  const Cell({
    this.value = 0,
    this.solution = 0,
    this.isGiven = false,
    this.notes = const [],
    this.colorIndex = 0,
    this.evenOdd = 0,
  });

  /// Derived state based on current value vs solution.
  CellState get state {
    if (isGiven) return CellState.given;
    if (value == 0) return CellState.empty;
    if (value == solution) return CellState.correct;
    return CellState.incorrect;
  }

  bool get isEmpty => value == 0;
  bool get hasNotes => notes.isNotEmpty;

  Cell copyWith({
    int? value,
    int? solution,
    bool? isGiven,
    List<int>? notes,
    int? colorIndex,
    int? evenOdd,
  }) {
    return Cell(
      value: value ?? this.value,
      solution: solution ?? this.solution,
      isGiven: isGiven ?? this.isGiven,
      notes: notes ?? this.notes,
      colorIndex: colorIndex ?? this.colorIndex,
      evenOdd: evenOdd ?? this.evenOdd,
    );
  }

  Map<String, dynamic> toJson() => {
        'value': value,
        'solution': solution,
        'isGiven': isGiven,
        'notes': notes,
        'colorIndex': colorIndex,
        'evenOdd': evenOdd,
      };

  factory Cell.fromJson(Map<String, dynamic> json) {
    return Cell(
      value: json['value'] as int? ?? 0,
      solution: json['solution'] as int? ?? 0,
      isGiven: json['isGiven'] as bool? ?? false,
      notes: (json['notes'] as List<dynamic>?)?.cast<int>() ?? const [],
      colorIndex: json['colorIndex'] as int? ?? 0,
      evenOdd: json['evenOdd'] as int? ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Cell &&
          value == other.value &&
          solution == other.solution &&
          isGiven == other.isGiven &&
          colorIndex == other.colorIndex &&
          evenOdd == other.evenOdd;

  @override
  int get hashCode => Object.hash(value, solution, isGiven, colorIndex, evenOdd);

  @override
  String toString() => 'Cell(value=$value, given=$isGiven)';
}
