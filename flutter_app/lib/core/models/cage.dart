/// Killer Sudoku cage model.
///
/// A cage is a group of cells whose values must sum to [sum]
/// and contain no duplicates.

import 'cell.dart';

/// A single killer cage consisting of [cells] that must sum to [sum].
class Cage {
  /// Cells belonging to this cage.
  final List<CellPosition> cells;

  /// Target sum for the cage.
  final int sum;

  const Cage({required this.cells, required this.sum});

  /// Number of cells in this cage.
  int get size => cells.length;

  Cage copyWith({List<CellPosition>? cells, int? sum}) {
    return Cage(
      cells: cells ?? this.cells,
      sum: sum ?? this.sum,
    );
  }

  Map<String, dynamic> toJson() => {
        'cells': cells.map((c) => c.toJson()).toList(),
        'sum': sum,
      };

  factory Cage.fromJson(Map<String, dynamic> json) {
    return Cage(
      cells: (json['cells'] as List<dynamic>)
          .map((c) => CellPosition.fromJson(c as Map<String, dynamic>))
          .toList(),
      sum: json['sum'] as int,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Cage && sum == other.sum && _listEquals(cells, other.cells);

  @override
  int get hashCode => Object.hash(sum, cells.length);

  @override
  String toString() => 'Cage(sum=$sum, cells=${cells.length})';

  static bool _listEquals(List<CellPosition> a, List<CellPosition> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
