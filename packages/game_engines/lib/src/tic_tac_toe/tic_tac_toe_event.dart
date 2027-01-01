import 'package:gn_game_engines/src/tic_tac_toe/tic_tac_toe_position.dart';

/// How a game ends, by the server's names.
enum TicTacToeEnd {
  /// Three in a row.
  row,

  /// No cell is left, and nobody has three in a row.
  full,
}

/// A mark as the screens show it, with the board after it. [toMap] and
/// [TicTacToeEvent.fromMap] are the server's form.
final class TicTacToeEvent {
  const TicTacToeEvent({
    required this.position,
    required this.xSeat,
    required this.cell,
    this.isAuto = false,
  });

  factory TicTacToeEvent.fromMap(Map<String, Object?> map) => TicTacToeEvent(
    position: TicTacToePosition.fromText(map['b']! as String),
    xSeat: (map['x'] as num?)?.toInt() ?? 0,
    cell: (map['mv']! as num).toInt(),
    isAuto: map['auto'] == true,
  );

  /// Whether [map] is one.
  static bool isIn(Map<String, Object?>? map) =>
      map?['b'] is String && map?['mv'] is num;

  final TicTacToePosition position;
  final int xSeat;
  final int cell;
  final bool isAuto;

  TicTacToeMark get mark => position.marks[cell]!;

  TicTacToeEnd? get end => position.won != null
      ? TicTacToeEnd.row
      : position.isFull
      ? TicTacToeEnd.full
      : null;

  TicTacToeMark? get winner => position.winner;

  Map<String, Object?> toMap() => {
    'b': position.text,
    'x': xSeat,
    'mv': cell,
    'end': end?.name,
    'win': winner?.code ?? 0,
    'auto': isAuto,
  };
}
