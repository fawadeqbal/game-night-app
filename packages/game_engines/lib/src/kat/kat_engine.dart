import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/kat/kat_brain.dart';
import 'package:gn_game_engines/src/kat/kat_event.dart';
import 'package:gn_game_engines/src/kat/kat_position.dart';
import 'package:gn_game_engines/src/kat/kat_rulebook.dart';
import 'package:gn_game_engines/src/kat/kat_state.dart';

/// Kat, the game the world calls nine men's morris. By the rules of the
/// server's `kat_play`.
///
/// Two players place their pieces and then move them along the lines. Three in
/// a row, a kat, takes a piece of the other player. Down to two pieces, or
/// without a move, a player has lost.
final class KatEngine implements GameEngine<KatState, KatMove> {
  const KatEngine();

  static const _win = 2;
  static const _draw = 1;

  @override
  GameKind get kind => GameKind.kat;

  @override
  KatState start(GameRules rules, int players, {int round = 1}) => KatState(
    rules: rules as KatRules,
    position: KatPosition.start(rules),
    lightSeat: round.isOdd ? 0 : 1,
    seats: [for (var seat = 0; seat < players; seat++) KatSeat(seat: seat)],
  );

  /// The server keeps the board only in the newest move. This phone keeps it
  /// in the room, with the positions that were there.
  @override
  KatState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players, :lastMove) = snapshot;
    final rules = room.rules as KatRules;
    final data = KatEvent.isIn(room.state)
        ? room.state
        : lastMove?.round == room.round && KatEvent.isIn(lastMove?.data)
        ? lastMove!.data
        : null;
    final light = room.state['w'] ?? data?['w'] ?? room.turnSeat ?? 0;
    return KatState(
      rules: rules,
      position: data == null
          ? KatPosition.start(rules)
          : KatPosition.fromMap(data),
      lightSeat: (light as num).toInt(),
      isOver: room.turnSeat == null,
      seen: (room.state['seen'] as Map?)?.cast<String, int>() ?? const {},
      seats: [
        for (final RoomPlayer(:seat, :score, :state) in players)
          KatSeat(
            seat: seat,
            score: score,
            turns: [
              for (final turn in state['results'] as List? ?? const <Object?>[])
                KatTurn.fromMap((turn as Map).cast()),
            ],
          ),
      ],
    );
  }

  @override
  RoomSnapshot write(KatState state, RoomSnapshot snapshot) =>
      snapshot.copyWith(
        room: snapshot.room.copyWith(
          turnSeat: state.turn,
          status: state.isOver ? RoomStatus.finished : RoomStatus.playing,
          state: {
            ...state.position.toMap(state.book.board.size),
            'w': state.lightSeat,
            'seen': state.seen,
          },
        ),
        players: [
          for (final player in snapshot.players)
            switch (state.at(player.seat)) {
              null => player,
              final seat => player.copyWith(
                score: seat.score,
                state: {
                  'results': [for (final turn in seat.turns) turn.toMap()],
                },
              ),
            },
        ],
      );

  @override
  KatMove? readMove(Map<String, Object?> data) => switch (data['mv']) {
    final Map<dynamic, dynamic> move => KatMove.fromMap(move.cast()),
    _ => null,
  };

  @override
  bool allows(KatState state, KatMove move) =>
      !state.isOver && state.book.problem(state.position, move) == null;

  @override
  KatMove choose(
    KatState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) => KatBrain(state.book, random, level).best(state.position, state.seen);

  @override
  KatMove standIn(KatState state, Random random) => choose(state, random);

  @override
  KatState? passOn(KatState state) => null;

  @override
  Played<KatState> play(KatState state, KatMove move) {
    final KatState(:book, :position, :turn) = state;
    final problem = turn == null
        ? 'the game is over'
        : book.problem(position, move);
    if (problem != null) throw IllegalMove(problem);
    final outcome = book.play(position, move, state.seen);
    final (position: next, :mills, :end, :winner, :key) = outcome;
    final made = KatTurn(
      move,
      mills: mills,
      hasFlown: move.from != null && book.canFly(position, position.side),
    );
    final seats = [
      for (final one in state.seats)
        if (one.seat == turn) one.after(made) else one,
    ];
    return Played(
      KatState(
        rules: state.rules,
        position: next,
        lightSeat: state.lightSeat,
        isOver: end != null,
        seen: key == null
            ? state.seen
            : {...state.seen, key: (state.seen[key] ?? 0) + 1},
        seats: end == null ? seats : _scored(state, seats, winner),
      ),
      KatEvent(
        position: next,
        lightSeat: state.lightSeat,
        turn: made,
        end: end,
        winner: winner,
        key: key,
      ).toMap(book.board.size),
    );
  }

  /// The game as the players end it themselves: the player in seat [gaveUp]
  /// does, or without one they agree to a draw.
  Played<KatState> conclude(KatState state, {int? gaveUp}) {
    final KatState(:position, :book) = state;
    final winner = gaveUp == null ? null : state.sideOf(gaveUp).other;
    return Played(
      KatState(
        rules: state.rules,
        position: position,
        lightSeat: state.lightSeat,
        isOver: true,
        seen: state.seen,
        seats: _scored(state, state.seats, winner),
      ),
      KatEvent(
        position: position,
        lightSeat: state.lightSeat,
        turn: null,
        end: winner == null ? KatEnd.agree : KatEnd.resign,
        winner: winner,
      ).toMap(book.board.size),
    );
  }

  static List<KatSeat> _scored(
    KatState state,
    List<KatSeat> seats,
    KatSide? winner,
  ) => [
    for (final one in seats)
      one.ended(
        winner == null
            ? _draw
            : state.sideOf(one.seat) == winner
            ? _win
            : 0,
      ),
  ];
}
