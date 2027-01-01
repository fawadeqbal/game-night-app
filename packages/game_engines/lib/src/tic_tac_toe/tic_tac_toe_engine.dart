import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/tic_tac_toe/tic_tac_toe_brain.dart';
import 'package:gn_game_engines/src/tic_tac_toe/tic_tac_toe_event.dart';
import 'package:gn_game_engines/src/tic_tac_toe/tic_tac_toe_position.dart';
import 'package:gn_game_engines/src/tic_tac_toe/tic_tac_toe_state.dart';

/// A mark in a [cell], 0 to 8 from the top left.
final class TicTacToeMove {
  const TicTacToeMove(this.cell);

  final int cell;
}

/// Tic tac toe. By the rules of the server's `tic_tac_toe_mark_for`.
///
/// Two players take turns to mark an empty cell. The first with three in a
/// row wins, across, down or from corner to corner. A full board without one
/// is a draw. X goes first, and the marks swap with every game in a room.
final class TicTacToeEngine
    implements GameEngine<TicTacToeState, TicTacToeMove> {
  const TicTacToeEngine();

  static const _win = 2;
  static const _draw = 1;

  @override
  GameKind get kind => GameKind.ticTacToe;

  @override
  TicTacToeState start(GameRules rules, int players, {int round = 1}) =>
      TicTacToeState(
        rules: rules as TicTacToeRules,
        position: TicTacToePosition.empty,
        xSeat: round.isOdd ? 0 : 1,
        seats: [
          for (var seat = 0; seat < players; seat++) TicTacToeSeat(seat: seat),
        ],
      );

  /// The board is in the room. Once someone left, only the newest move still
  /// has it.
  @override
  TicTacToeState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players, :lastMove) = snapshot;
    final data = room.state['b'] is String
        ? room.state
        : lastMove?.round == room.round && TicTacToeEvent.isIn(lastMove?.data)
        ? lastMove!.data
        : null;
    final x = room.state['x'] ?? data?['x'] ?? room.turnSeat ?? 0;
    return TicTacToeState(
      rules: room.rules as TicTacToeRules,
      position: data == null
          ? TicTacToePosition.empty
          : TicTacToePosition.fromText(data['b']! as String),
      xSeat: (x as num).toInt(),
      isOver: room.turnSeat == null,
      seats: [
        for (final RoomPlayer(:seat, :score, :state) in players)
          TicTacToeSeat(
            seat: seat,
            score: score,
            turns: [
              for (final turn in state['results'] as List? ?? const <Object?>[])
                TicTacToeTurn.fromMap((turn as Map).cast()),
            ],
          ),
      ],
    );
  }

  @override
  RoomSnapshot write(TicTacToeState state, RoomSnapshot snapshot) =>
      snapshot.copyWith(
        room: snapshot.room.copyWith(
          turnSeat: state.turn,
          status: state.isOver ? RoomStatus.finished : RoomStatus.playing,
          state: {'x': state.xSeat, 'b': state.position.text},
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
  TicTacToeMove? readMove(Map<String, Object?> data) => switch (data['mv']) {
    final num cell => TicTacToeMove(cell.toInt()),
    _ => null,
  };

  @override
  bool allows(TicTacToeState state, TicTacToeMove move) =>
      state.turn != null && state.position.open.contains(move.cell);

  @override
  TicTacToeMove choose(
    TicTacToeState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) => TicTacToeMove(TicTacToeBrain(random, level).best(state.position));

  @override
  TicTacToeMove standIn(TicTacToeState state, Random random) =>
      choose(state, random);

  @override
  TicTacToeState? passOn(TicTacToeState state) => null;

  @override
  Played<TicTacToeState> play(TicTacToeState state, TicTacToeMove move) {
    if (!allows(state, move)) throw const IllegalMove('that cell is taken');
    final turn = state.turn;
    final event = TicTacToeEvent(
      position: state.position.marked(move.cell),
      xSeat: state.xSeat,
      cell: move.cell,
    );
    final isOver = event.end != null;
    return Played(
      TicTacToeState(
        rules: state.rules,
        position: event.position,
        xSeat: state.xSeat,
        isOver: isOver,
        seats: [
          for (final one in state.seats)
            TicTacToeSeat(
              seat: one.seat,
              score: !isOver
                  ? one.score
                  : event.winner == null
                  ? _draw
                  : one.seat == turn
                  ? _win
                  : 0,
              turns: [
                ...one.turns,
                if (one.seat == turn) TicTacToeTurn(move.cell),
              ],
            ),
        ],
      ),
      event.toMap(),
    );
  }
}
