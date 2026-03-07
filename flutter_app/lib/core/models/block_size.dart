/// Block (box) dimensions for Sudoku grids.
///
/// Maps board sizes to their corresponding block dimensions:
/// - 4x4  -> 2x2
/// - 6x6  -> 2x3
/// - 9x9  -> 3x3
/// - 12x12 -> 3x4
/// - 16x16 -> 4x4

/// Block dimensions within a Sudoku board.
class BlockSize {
  /// Number of rows in a block.
  final int rows;

  /// Number of columns in a block.
  final int cols;

  const BlockSize({required this.rows, required this.cols});

  BlockSize copyWith({int? rows, int? cols}) {
    return BlockSize(rows: rows ?? this.rows, cols: cols ?? this.cols);
  }

  Map<String, dynamic> toJson() => {'rows': rows, 'cols': cols};

  factory BlockSize.fromJson(Map<String, dynamic> json) {
    return BlockSize(
      rows: json['rows'] as int,
      cols: json['cols'] as int,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlockSize && rows == other.rows && cols == other.cols;

  @override
  int get hashCode => rows.hashCode ^ (cols.hashCode << 16);

  @override
  String toString() => 'BlockSize(${rows}x$cols)';

  /// Get the [BlockSize] for a given [boardSize].
  ///
  /// Throws [ArgumentError] if the board size is not supported.
  static BlockSize fromBoardSize(int boardSize) {
    switch (boardSize) {
      case 4:
        return const BlockSize(rows: 2, cols: 2);
      case 6:
        return const BlockSize(rows: 2, cols: 3);
      case 9:
        return const BlockSize(rows: 3, cols: 3);
      case 12:
        return const BlockSize(rows: 3, cols: 4);
      case 16:
        return const BlockSize(rows: 4, cols: 4);
      default:
        throw ArgumentError('Unsupported board size: $boardSize');
    }
  }
}

/// Board configuration for a given size.
class BoardConfig {
  final int size;
  final BlockSize blockSize;
  final int numRange;
  final int totalCells;

  const BoardConfig({
    required this.size,
    required this.blockSize,
    required this.numRange,
    required this.totalCells,
  });

  /// All supported board configurations.
  static const Map<int, BoardConfig> configs = {
    4: BoardConfig(
      size: 4,
      blockSize: BlockSize(rows: 2, cols: 2),
      numRange: 4,
      totalCells: 16,
    ),
    6: BoardConfig(
      size: 6,
      blockSize: BlockSize(rows: 2, cols: 3),
      numRange: 6,
      totalCells: 36,
    ),
    9: BoardConfig(
      size: 9,
      blockSize: BlockSize(rows: 3, cols: 3),
      numRange: 9,
      totalCells: 81,
    ),
    12: BoardConfig(
      size: 12,
      blockSize: BlockSize(rows: 3, cols: 4),
      numRange: 12,
      totalCells: 144,
    ),
    16: BoardConfig(
      size: 16,
      blockSize: BlockSize(rows: 4, cols: 4),
      numRange: 16,
      totalCells: 256,
    ),
  };

  /// Supported board sizes.
  static const List<int> supportedSizes = [4, 6, 9, 12, 16];

  /// Number of blanks to remove per difficulty per board size.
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

  /// Get the difficulty range (min, max blanks) for a given size and difficulty.
  static List<int> getDifficultyRange(int boardSize, String difficulty) {
    final ranges = difficultyRanges[boardSize];
    if (ranges == null) {
      throw ArgumentError('Unsupported board size: $boardSize');
    }
    return ranges[difficulty] ?? ranges['easy']!;
  }
}
