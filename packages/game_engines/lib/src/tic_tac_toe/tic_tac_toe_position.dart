/// X always goes first. The stored form of each is its [code].
enum TicTacToeMark {
  x,
  o;

  int get code => index + 1;
  TicTacToeMark get other => this == x ? o : x;

  static TicTacToeMark? of(Object? code) => switch (code) {
    1 => x,
    2 => o,
    _ => null,
  };
}

/// The marks on the nine cells, counted from 0 at the top left, row by row.
final class TicTacToePosition {
  const TicTacToePosition(this.marks);

  /// One character a cell: 0 empty, 1 X, 2 O.
  factory TicTacToePosition.fromText(String text) => TicTacToePosition([
    for (var cell = 0; cell < cells; cell++)
      cell < text.length ? TicTacToeMark.of(int.tryParse(text[cell])) : null,
  ]);

  static const cells = 9;

  /// Cells in a row of the board.
  static const side = 3;

  static const empty = TicTacToePosition([
    null, null, null, //
    null, null, null,
    null, null, null,
  ]);

  /// Every three in a row, from one end to the other.
  static const rows = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  final List<TicTacToeMark?> marks;

  String get text => [for (final mark in marks) mark?.code ?? 0].join();

  /// How many marks there are.
  int get made => marks.nonNulls.length;

  /// Whose mark goes next.
  TicTacToeMark get next => made.isEven ? TicTacToeMark.x : TicTacToeMark.o;

  bool get isFull => made == cells;

  List<int> get open => [
    for (var cell = 0; cell < cells; cell++)
      if (marks[cell] == null) cell,
  ];

  /// The three in a row that won, or null.
  List<int>? get won {
    for (final row in rows) {
      final mark = marks[row.first];
      if (mark != null && row.every((cell) => marks[cell] == mark)) return row;
    }
    return null;
  }

  TicTacToeMark? get winner => switch (won) {
    null => null,
    final row => marks[row.first],
  };

  /// With [next] in [cell].
  TicTacToePosition marked(int cell) => TicTacToePosition([
    for (var at = 0; at < cells; at++) at == cell ? next : marks[at],
  ]);

  /// Without what is in [cell].
  TicTacToePosition cleared(int cell) => TicTacToePosition([
    for (var at = 0; at < cells; at++) at == cell ? null : marks[at],
  ]);

  /// The cells where [mark] makes three in a row at once.
  List<int> winsFor(TicTacToeMark mark) => [
    for (final cell in open)
      if (rows.any(
        (row) =>
            row.contains(cell) &&
            row.every((at) => at == cell || marks[at] == mark),
      ))
        cell,
  ];
}
