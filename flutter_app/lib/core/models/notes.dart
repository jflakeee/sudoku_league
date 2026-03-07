/// Pencil-mark (notes) model for the Sudoku board.
///
/// Each cell can hold a set of candidate digits as pencil marks.
/// Represented as a 2D list of sorted integer lists for serialisation.

import 'block_size.dart';

/// Manages pencil-mark notes for every cell on the board.
class Notes {
  /// Board dimension (e.g. 9 for 9x9).
  final int boardSize;

  /// Block dimensions.
  final BlockSize blockSize;

  /// Variant identifier (used for extra constraint clearing).
  final String variant;

  /// Internal grid: _grid[row][col] = sorted list of candidate digits.
  final List<List<List<int>>> _grid;

  Notes({
    required this.boardSize,
    BlockSize? blockSize,
    this.variant = 'standard',
    List<List<List<int>>>? grid,
  })  : blockSize = blockSize ?? BlockSize.fromBoardSize(boardSize),
        _grid = grid ?? _createEmptyGrid(boardSize);

  // ---------------------------------------------------------------------------
  // Factory / creation
  // ---------------------------------------------------------------------------

  /// Create an empty notes grid for the given board size.
  static List<List<List<int>>> _createEmptyGrid(int boardSize) {
    return List.generate(
      boardSize,
      (_) => List.generate(boardSize, (_) => <int>[]),
    );
  }

  /// Create a deep copy of notes data.
  static List<List<List<int>>> _deepCopyGrid(List<List<List<int>>> source) {
    return source
        .map((row) => row.map((cell) => List<int>.from(cell)).toList())
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Accessors
  // ---------------------------------------------------------------------------

  /// Get the sorted list of notes for a cell.
  List<int> get(int row, int col) => _grid[row][col];

  /// Whether a cell has a specific note.
  bool hasNote(int row, int col, int num) => _grid[row][col].contains(num);

  /// Whether a cell has no notes at all.
  bool isEmpty(int row, int col) => _grid[row][col].isEmpty;

  // ---------------------------------------------------------------------------
  // Mutations (return new Notes instance for immutability)
  // ---------------------------------------------------------------------------

  /// Toggle a pencil-mark digit. Returns a new [Notes] with the change applied.
  Notes toggle(int row, int col, int num) {
    final newGrid = _deepCopyGrid(_grid);
    final cell = newGrid[row][col];
    if (cell.contains(num)) {
      cell.remove(num);
    } else {
      cell.add(num);
      cell.sort();
    }
    return _copyWithGrid(newGrid);
  }

  /// Clear all notes from a cell.
  Notes clearCell(int row, int col) {
    final newGrid = _deepCopyGrid(_grid);
    newGrid[row][col] = <int>[];
    return _copyWithGrid(newGrid);
  }

  /// Set notes for a specific cell (used for undo restore).
  Notes setNotes(int row, int col, List<int> notes) {
    final newGrid = _deepCopyGrid(_grid);
    newGrid[row][col] = List<int>.from(notes)..sort();
    return _copyWithGrid(newGrid);
  }

  /// Remove a digit from all cells related to (row, col): same row, column, block.
  Notes removeFromRelated(int row, int col, int num) {
    final newGrid = _deepCopyGrid(_grid);

    // Same row
    for (int c = 0; c < boardSize; c++) {
      newGrid[row][c].remove(num);
    }

    // Same column
    for (int r = 0; r < boardSize; r++) {
      newGrid[r][col].remove(num);
    }

    // Same block
    final blockRow = (row ~/ blockSize.rows) * blockSize.rows;
    final blockCol = (col ~/ blockSize.cols) * blockSize.cols;
    for (int r = blockRow; r < blockRow + blockSize.rows; r++) {
      for (int c = blockCol; c < blockCol + blockSize.cols; c++) {
        newGrid[r][c].remove(num);
      }
    }

    return _copyWithGrid(newGrid);
  }

  /// Clear all notes on the entire board.
  Notes clearAll() {
    return Notes(
      boardSize: boardSize,
      blockSize: blockSize,
      variant: variant,
    );
  }

  // ---------------------------------------------------------------------------
  // Copy helper
  // ---------------------------------------------------------------------------

  Notes _copyWithGrid(List<List<List<int>>> newGrid) {
    return Notes(
      boardSize: boardSize,
      blockSize: blockSize,
      variant: variant,
      grid: newGrid,
    );
  }

  Notes copyWith({
    int? boardSize,
    BlockSize? blockSize,
    String? variant,
    List<List<List<int>>>? grid,
  }) {
    return Notes(
      boardSize: boardSize ?? this.boardSize,
      blockSize: blockSize ?? this.blockSize,
      variant: variant ?? this.variant,
      grid: grid != null ? _deepCopyGrid(grid) : _deepCopyGrid(_grid),
    );
  }

  // ---------------------------------------------------------------------------
  // Serialisation
  // ---------------------------------------------------------------------------

  /// Serialise to a JSON-safe 3D list.
  List<List<List<int>>> toJson() {
    return _grid
        .map((row) => row.map((cell) => List<int>.from(cell)).toList())
        .toList();
  }

  /// Restore from serialised data.
  factory Notes.fromJson(
    List<dynamic> data, {
    required int boardSize,
    BlockSize? blockSize,
    String variant = 'standard',
  }) {
    final bs = blockSize ?? BlockSize.fromBoardSize(boardSize);
    if (data.length != boardSize) {
      return Notes(boardSize: boardSize, blockSize: bs, variant: variant);
    }

    final grid = data.map<List<List<int>>>((row) {
      if (row is! List || row.length != boardSize) {
        return List.generate(boardSize, (_) => <int>[]);
      }
      return (row as List).map<List<int>>((cell) {
        if (cell is! List) return <int>[];
        return (cell as List)
            .where((n) => n is int && n >= 1 && n <= boardSize)
            .cast<int>()
            .toList()
          ..sort();
      }).toList();
    }).toList();

    return Notes(
      boardSize: boardSize,
      blockSize: bs,
      variant: variant,
      grid: grid,
    );
  }

  @override
  String toString() => 'Notes(boardSize=$boardSize, variant=$variant)';
}
