import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

final class _Seat implements SeatState {
  const _Seat(this.seat, this.score);

  @override
  final int seat;
  @override
  final int score;
}

final class _Count implements GameState {
  const _Count(this.seats, this.turn);

  @override
  final List<_Seat> seats;
  @override
  final int? turn;
  @override
  Map<int, int>? get places => turn == null ? placesByScore(seats) : null;
}

/// A tiny made-up game to test the interface: first to 3 points wins, and a
/// move is worth 1 or 2.
final class _CountTo3 implements GameEngine<_Count, int> {
  @override
  GameKind get kind => GameKind.doubleSix;

  @override
  _Count start(GameRules rules, int players, {int round = 1}) =>
      _Count([for (var i = 0; i < players; i++) _Seat(i, 0)], 0);

  @override
  _Count read(RoomSnapshot room) => _Count([
    for (final player in room.players) _Seat(player.seat, player.score),
  ], room.room.turnSeat);

  @override
  RoomSnapshot write(_Count state, RoomSnapshot room) => room.copyWith(
    room: room.room.copyWith(turnSeat: state.turn),
    players: [
      for (final player in room.players)
        player.copyWith(score: state.seats[player.seat].score),
    ],
  );

  @override
  int? readMove(Map<String, Object?> data) => data['add'] as int?;

  @override
  bool allows(_Count state, int move) =>
      state.turn != null && (move == 1 || move == 2);

  @override
  int standIn(_Count state, Random random) => 1;

  @override
  _Count? passOn(_Count state) => null;

  @override
  Played<_Count> play(_Count state, int move) {
    if (!allows(state, move)) throw const IllegalMove('1 or 2');
    final turn = state.turn!;
    final seats = [
      for (final seat in state.seats)
        seat.seat == turn ? _Seat(turn, seat.score + move) : seat,
    ];
    final isOver = seats[turn].score >= 3;
    return Played(_Count(seats, isOver ? null : (turn + 1) % seats.length), {
      'add': move,
    });
  }

  @override
  int choose(_Count state, Random random, {BotLevel level = BotLevel.medium}) =>
      1 + random.nextInt(2);
}

void main() {
  test('the registry finds an engine by kind', () {
    final engines = GameEngines([_CountTo3()]);
    expect(engines[GameKind.doubleSix], isA<_CountTo3>());
    expect(engines[GameKind.carrom], isNull);
    expect(engines.kinds, [GameKind.doubleSix]);
  });

  test('the same moves give the same game', () {
    final game = _CountTo3();
    final random = Random(1);
    final moves = <Map<String, Object?>>[];
    var state = game.start(const GameRules.doubleSix(), 2);
    while (state.turn != null) {
      final played = game.play(state, game.choose(state, random));
      moves.add(played.event);
      state = played.state;
    }
    var again = game.start(const GameRules.doubleSix(), 2);
    for (final move in moves) {
      again = game.play(again, game.readMove(move)!).state;
    }
    expect(again.places, state.places);
    expect(() => game.play(again, 1), throwsA(isA<IllegalMove>()));
  });

  test('equal scores share a place', () {
    expect(
      placesByScore(const [_Seat(0, 4), _Seat(1, 9), _Seat(2, 4), _Seat(3, 1)]),
      {0: 2, 1: 1, 2: 2, 3: 4},
    );
  });
}
