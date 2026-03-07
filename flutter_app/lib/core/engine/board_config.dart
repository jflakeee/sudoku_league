/// Board Configuration Module
///
/// Centralized board size configuration for multi-size Sudoku support.
/// Ported from `src/js/core/board-config.js`.
library;

/// Block dimensions for a given board size.
class BlockSize {
  final int rows;
  final int cols;

  const BlockSize(this.rows, this.cols);

  @override
  String toString() => 'BlockSize($rows, $cols)';

  @override
  bool operator ==(Object other) =>
      other is BlockSize && other.rows == rows && other.cols == cols;

  @override
  int get hashCode => rows.hashCode ^ cols.hashCode;
}

/// Configuration for a specific board size.
class BoardSizeConfig {
  final int size;
  final int blockRows;
  final int blockCols;
  final int numRange;
  final int totalCells;

  const BoardSizeConfig({
    required this.size,
    required this.blockRows,
    required this.blockCols,
    required this.numRange,
    required this.totalCells,
  });

  BlockSize get blockSize => BlockSize(blockRows, blockCols);
}

/// Static board configuration utilities.
class BoardConfig {
  BoardConfig._();

  /// All supported board configurations.
  static const Map<int, BoardSizeConfig> configs = {
    4: BoardSizeConfig(
        size: 4, blockRows: 2, blockCols: 2, numRange: 4, totalCells: 16),
    6: BoardSizeConfig(
        size: 6, blockRows: 2, blockCols: 3, numRange: 6, totalCells: 36),
    9: BoardSizeConfig(
        size: 9, blockRows: 3, blockCols: 3, numRange: 9, totalCells: 81),
    12: BoardSizeConfig(
        size: 12, blockRows: 3, blockCols: 4, numRange: 12, totalCells: 144),
    16: BoardSizeConfig(
        size: 16, blockRows: 4, blockCols: 4, numRange: 16, totalCells: 256),
  };

  /// Difficulty ranges by board size.
  /// Each entry maps difficulty → [minCellsToRemove, maxCellsToRemove].
  static const Map<int, Map<String, List<int>>> difficultyRanges = {
    4: {
      'easy': [5, 6],
      'normal': [7, 8],
      'hard': [9, 10],
      'expert': [10, 11],
      'master': [11, 12],
    },
    6: {
      'easy': [14, 16],
      'normal': [17, 20],
      'hard': [21, 24],
      'expert': [25, 28],
      'master': [29, 32],
    },
    9: {
      'easy': [36, 40],
      'normal': [41, 46],
      'hard': [47, 51],
      'expert': [52, 55],
      'master': [56, 60],
    },
    12: {
      'easy': [60, 72],
      'normal': [73, 88],
      'hard': [89, 103],
      'expert': [104, 115],
      'master': [116, 126],
    },
    16: {
      'easy': [110, 128],
      'normal': [129, 154],
      'hard': [155, 179],
      'expert': [180, 200],
      'master': [201, 220],
    },
  };

  /// Supported board sizes.
  static List<int> get supportedSizes => configs.keys.toList()..sort();

  /// Get block dimensions for the given board size.
  ///
  /// Throws [ArgumentError] if [boardSize] is not supported.
  static BlockSize getBlockSize(int boardSize) {
    final config = configs[boardSize];
    if (config == null) {
      throw ArgumentError('Unsupported board size: $boardSize');
    }
    return config.blockSize;
  }

  /// Get the difficulty range (min, max cells to remove) for
  /// the given [boardSize] and [difficulty].
  ///
  /// Returns the `easy` range as fallback if [difficulty] is unknown.
  /// Throws [ArgumentError] if [boardSize] is not supported.
  static (int min, int max) getEmptyCellRange(int boardSize, String difficulty) {
    final ranges = difficultyRanges[boardSize];
    if (ranges == null) {
      throw ArgumentError('Unsupported board size: $boardSize');
    }
    final range = ranges[difficulty] ?? ranges['easy']!;
    return (range[0], range[1]);
  }

  /// Get the full [BoardSizeConfig] for the given [boardSize].
  ///
  /// Throws [ArgumentError] if [boardSize] is not supported.
  static BoardSizeConfig getConfig(int boardSize) {
    final config = configs[boardSize];
    if (config == null) {
      throw ArgumentError('Unsupported board size: $boardSize');
    }
    return config;
  }
}
