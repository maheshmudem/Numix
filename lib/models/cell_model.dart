class Cell {
  final int row;
  final int col;
  int value; // 0 means empty
  final int givenValue; // The initial puzzle value
  Set<int> notes; // Pencil marks

  Cell({
    required this.row,
    required this.col,
    required this.value,
    required this.givenValue,
    Set<int>? notes,
  }) : notes = notes ?? {};

  // Create a copy with modified fields
  Cell copyWith({
    int? value,
    Set<int>? notes,
  }) {
    return Cell(
      row: row,
      col: col,
      value: value ?? this.value,
      givenValue: givenValue,
      notes: notes != null ? Set.from(notes) : Set.from(this.notes),
    );
  }

  // Check if cell is given (read-only)
  bool get isGiven => givenValue != 0;

  // Check if cell is empty
  bool get isEmpty => value == 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Cell &&
          runtimeType == other.runtimeType &&
          row == other.row &&
          col == other.col &&
          value == other.value &&
          givenValue == other.givenValue;

  @override
  int get hashCode => Object.hash(row, col, value, givenValue);
}
