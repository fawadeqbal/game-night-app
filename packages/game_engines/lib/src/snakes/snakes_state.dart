import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/snakes/snakes_roll.dart';

final class SnakesSeat implements SeatState {
  const SnakesSeat({
    required this.seat,
    this.square = 0,
    this.moves = const [],
    this.place,
  });

  @override
  final int seat;

  /// Where the pawn is. 0 is off the board, before the first roll.
  final int square;
  final List<SnakesMove> moves;

  /// The place they finished in. Null while they race.
  final int? place;

  @override
  int get score => square;

  int get ladders => _count((move) => move.via == SnakesVia.ladder);
  int get snakes => _count((move) => move.via == SnakesVia.snake);

  int _count(bool Function(SnakesMove move) test) => moves.where(test).length;

  SnakesSeat after(SnakesMove move, {int? place}) => SnakesSeat(
    seat: seat,
    square: move.to,
    moves: [...moves, move],
    place: place,
  );

  SnakesSeat finished(int place) =>
      SnakesSeat(seat: seat, square: square, moves: moves, place: place);
}

final class SnakesState implements GameState {
  const SnakesState({
    required this.rules,
    required this.seats,
    required this.turn,
    this.sixes = 0,
  });

  final SnakesRules rules;
  @override
  final List<SnakesSeat> seats;
  @override
  final int? turn;

  /// Sixes the player whose turn it is has rolled in a row.
  final int sixes;

  SnakesSeat? at(int? seat) =>
      seats.where((one) => one.seat == seat).firstOrNull;

  /// Those who are not home yet.
  Iterable<SnakesSeat> get racing => seats.where((one) => one.place == null);

  @override
  Map<int, int>? get places => turn != null
      ? null
      : {for (final one in seats) one.seat: one.place ?? seats.length};
}
