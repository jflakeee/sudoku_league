/// Undo history entry model.
///
/// Records a single player action so it can be reversed.
/// Matches the web app's History action shape:
///   type: 'input' | 'note' | 'erase'
///   row, col, prevValue, newValue, prevNotes, newNotes

/// The kind of action recorded in the undo stack.
enum ActionType {
  /// A digit was placed in a cell.
  input,

  /// A pencil-mark note was toggled.
  note,

  /// A cell value or notes were erased.
  erase,
}

/// A single undo-able action.
class HistoryEntry {
  /// Kind of action.
  final ActionType type;

  /// Row index of the affected cell.
  final int row;

  /// Column index of the affected cell.
  final int col;

  /// Cell value before the action (0 = empty).
  final int prevValue;

  /// Cell value after the action (0 = empty).
  final int newValue;

  /// Notes snapshot before the action (sorted digit list).
  final List<int> prevNotes;

  /// Notes snapshot after the action (sorted digit list).
  final List<int> newNotes;

  const HistoryEntry({
    required this.type,
    required this.row,
    required this.col,
    this.prevValue = 0,
    this.newValue = 0,
    this.prevNotes = const [],
    this.newNotes = const [],
  });

  HistoryEntry copyWith({
    ActionType? type,
    int? row,
    int? col,
    int? prevValue,
    int? newValue,
    List<int>? prevNotes,
    List<int>? newNotes,
  }) {
    return HistoryEntry(
      type: type ?? this.type,
      row: row ?? this.row,
      col: col ?? this.col,
      prevValue: prevValue ?? this.prevValue,
      newValue: newValue ?? this.newValue,
      prevNotes: prevNotes ?? this.prevNotes,
      newNotes: newNotes ?? this.newNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'row': row,
        'col': col,
        'prevValue': prevValue,
        'newValue': newValue,
        'prevNotes': prevNotes,
        'newNotes': newNotes,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      type: _parseActionType(json['type'] as String?),
      row: json['row'] as int? ?? 0,
      col: json['col'] as int? ?? 0,
      prevValue: json['prevValue'] as int? ?? 0,
      newValue: json['newValue'] as int? ?? 0,
      prevNotes:
          (json['prevNotes'] as List<dynamic>?)?.cast<int>() ?? const [],
      newNotes:
          (json['newNotes'] as List<dynamic>?)?.cast<int>() ?? const [],
    );
  }

  static ActionType _parseActionType(String? value) {
    switch (value) {
      case 'input':
        return ActionType.input;
      case 'note':
        return ActionType.note;
      case 'erase':
        return ActionType.erase;
      default:
        return ActionType.input;
    }
  }

  @override
  String toString() =>
      'HistoryEntry($type, ($row,$col), $prevValue->$newValue)';
}
