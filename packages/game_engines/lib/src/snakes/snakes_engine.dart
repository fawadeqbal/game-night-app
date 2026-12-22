import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/snakes/snakes_board.dart';
import 'package:gn_game_engines/src/snakes/snakes_roll.dart';
import 'package:gn_game_engines/src/snakes/snakes_state.dart';

/// Snakes and ladders, by the rules of the server's `snakes_roll_for`. A move
/// is the face the die landed on.
///
/// Up a ladder from its foot, down a snake from its head. A six rolls again,
/// but the third in a row ends the turn. The first on 100 wins. With three or
/// more the rest race on for the next places, until one is left.
final class SnakesEngine implements GameEngine<SnakesState, int> {
  const SnakesEngine();

  /// With this many sixes in a row the turn is over.
  static const _mostSixes = 3;

  @override
  GameKind get kind => GameKind.snakes;

  @override
  SnakesState start(GameRules rules, int players, {int round = 1}) =>
      SnakesState(
        rules: rules as SnakesRules,
        seats: [
          for (var seat = 0; seat < players; seat++) SnakesSeat(seat: seat),
        ],
        turn: 0,
      );

  @override
  SnakesState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players) = snapshot;
    return SnakesState(
      rules: room.rules as SnakesRules,
      turn: room.turnSeat,
      sixes: (room.state['sixes'] as num?)?.toInt() ?? 0,
      seats: [
        for (final RoomPlayer(:seat, :score, :state) in players)
          SnakesSeat(
            seat: seat,
            // A game from history has only the score.
            square: (state['pos'] as num?)?.toInt() ?? score,
            place: (state['place'] as num?)?.toInt(),
            moves: [
              for (final move in state['results'] as List? ?? const <Object?>[])
                SnakesMove.fromMap((move as Map).cast()),
            ],
          ),
      ],
    );
  }

  @override
  RoomSnapshot write(SnakesState state, RoomSnapshot snapshot) {
    final bySeat = {for (final one in state.seats) one.seat: one};
    return snapshot.copyWith(
      room: snapshot.room.copyWith(
        turnSeat: state.turn,
        status: state.turn == null ? RoomStatus.finished : RoomStatus.playing,
        state: {if (state.sixes > 0) 'sixes': state.sixes},
      ),
      players: [
        for (final player in snapshot.players)
          switch (bySeat[player.seat]) {
            null => player,
            final seat => player.copyWith(
              score: seat.score,
              state: {
                'pos': seat.square,
                'results': [for (final move in seat.moves) move.toMap()],
                if (seat.place != null) 'place': seat.place,
              },
            ),
          },
      ],
    );
  }

  @override
  int? readMove(Map<String, Object?> data) => switch (data['dice']) {
    [final num face, ...] => face.toInt(),
    _ => null,
  };

  @override
  bool allows(SnakesState state, int move) =>
      state.turn != null && move >= 1 && move <= 6;

  @override
  int choose(
    SnakesState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) => 1 + random.nextInt(6);

  @override
  int standIn(SnakesState state, Random random) => choose(state, random);

  /// One who races alone has nobody left to race.
  @override
  SnakesState passOn(SnakesState state) {
    final SnakesState(:rules, :seats, :turn) = state;
    final racing = state.racing.toList();
    return racing.isEmpty || (racing.length == 1 && seats.length > 1)
        ? _finish(rules, seats)
        : SnakesState(rules: rules, seats: seats, turn: _next(racing, turn!));
  }

  @override
  Played<SnakesState> play(SnakesState state, int move) {
    if (!allows(state, move)) {
      throw IllegalMove('$move on the turn of ${state.turn}');
    }
    final rules = state.rules;
    final player = state.seats.firstWhere((one) => one.seat == state.turn);
    final walked = _walk(player.square, move, rules);
    final isHome = walked.to == SnakesBoard.goal;
    final sixes = move == 6 ? state.sixes + 1 : 0;
    final rollsAgain =
        !isHome && move == 6 && rules.sixRollsAgain && sixes < _mostSixes;
    final place = isHome ? state.seats.length - state.racing.length + 1 : null;
    final seats = [
      for (final one in state.seats)
        one.seat == player.seat ? one.after(walked, place: place) : one,
    ];
    final racing = seats.where((one) => one.place == null).toList();
    final isEnd = isHome && racing.length <= 1;
    return Played(
      isEnd
          ? _finish(rules, seats)
          : SnakesState(
              rules: rules,
              seats: seats,
              turn: rollsAgain ? player.seat : _next(racing, player.seat),
              sixes: rollsAgain ? sixes : 0,
            ),
      SnakesRoll(
        move: walked,
        rollsAgain: rollsAgain,
        sixes: sixes,
        place: place,
        isEnd: isEnd,
      ).toMap(),
    );
  }

  static SnakesMove _walk(int from, int face, SnakesRules rules) {
    final far = from + face;
    final isPast = far > SnakesBoard.goal;
    final land = !isPast
        ? far
        : rules.exact
        ? from
        : SnakesBoard.goal;
    return SnakesMove(
      face: face,
      from: from,
      land: land,
      to: SnakesBoard.after(land, rules.level),
      isOver: isPast && rules.exact,
    );
  }

  /// Round and round, past those who are home.
  static int _next(List<SnakesSeat> racing, int seat) => racing
      .firstWhere((one) => one.seat > seat, orElse: () => racing.first)
      .seat;

  /// Whoever is left takes the last place.
  static SnakesState _finish(SnakesRules rules, List<SnakesSeat> seats) =>
      SnakesState(
        rules: rules,
        turn: null,
        seats: [
          for (final one in seats)
            one.place == null ? one.finished(seats.length) : one,
        ],
      );
}
