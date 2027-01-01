import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/tic_tac_toe/tic_tac_toe_position.dart';

/// A mark as its player keeps it.
final class TicTacToeTurn {
  const TicTacToeTurn(this.cell, {this.isAuto = false});

  factory TicTacToeTurn.fromMap(Map<String, Object?> map) =>
      TicTacToeTurn((map['c']! as num).toInt(), isAuto: map['auto'] == true);

  final int cell;

  /// The clock played, not the player.
  final bool isAuto;

  Map<String, Object?> toMap() => {'c': cell, 'auto': isAuto};
}

final class TicTacToeSeat implements SeatState {
  const TicTacToeSeat({
    required this.seat,
    this.score = 0,
    this.turns = const [],
  });

  @override
  final int seat;

  /// 2 for a win, 1 for a draw.
  @override
  final int score;
  final List<TicTacToeTurn> turns;
}

final class TicTacToeState implements GameState {
  const TicTacToeState({
    required this.rules,
    required this.position,
    required this.xSeat,
    required this.seats,
    this.isOver = false,
  });

  final TicTacToeRules rules;
  final TicTacToePosition position;

  /// Who plays X. It changes with every game in a room.
  final int xSeat;
  @override
  final List<TicTacToeSeat> seats;
  final bool isOver;

  TicTacToeMark markOf(int seat) =>
      seat == xSeat ? TicTacToeMark.x : TicTacToeMark.o;

  int? seatOf(TicTacToeMark mark) =>
      seats.where((one) => markOf(one.seat) == mark).firstOrNull?.seat;

  TicTacToeSeat? at(int? seat) =>
      seats.where((one) => one.seat == seat).firstOrNull;

  @override
  int? get turn => isOver ? null : seatOf(position.next);

  @override
  Map<int, int>? get places => isOver ? placesByScore(seats) : null;
}
