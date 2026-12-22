import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/carrom/carrom_board.dart';
import 'package:gn_game_engines/src/carrom/carrom_brain.dart';
import 'package:gn_game_engines/src/carrom/carrom_event.dart';
import 'package:gn_game_engines/src/carrom/carrom_game.dart';
import 'package:gn_game_engines/src/carrom/carrom_physics.dart';
import 'package:gn_game_engines/src/carrom/carrom_rulebook.dart';
import 'package:gn_game_engines/src/carrom/carrom_state.dart';
import 'package:gn_game_engines/src/carrom/carrom_stroke.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// Carrom for two, or for two sides of two, by the rules of the server's
/// `carrom_shot`.
///
/// A move is a [CarromStroke]: the shot with where everything ended up. The
/// phone that shoots works that out with [strokeOf], because pieces have to
/// lie in the same place for everyone.
final class CarromEngine implements GameEngine<CarromState, CarromStroke> {
  const CarromEngine();

  @override
  GameKind get kind => GameKind.carrom;

  @override
  CarromState start(GameRules rules, int players, {int round = 1}) {
    final game = CarromGame.start([
      for (var seat = 0; seat < players; seat++) seat,
    ], target: (rules as CarromRules).target);
    return CarromState(
      rules: rules,
      game: game,
      pieces: CarromBoard.rack,
      seats: [
        for (var seat = 0; seat < players; seat++) CarromSeat(seat: seat),
      ],
      turn: game.breaker,
    );
  }

  /// The server empties the room when a game ends, so what is over is read
  /// from the last stroke.
  @override
  CarromState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players, :lastMove) = snapshot;
    final rules = room.rules as CarromRules;
    final last = lastMove?.round == room.round ? lastMove?.data : null;
    final CarromGame game;
    if (room.state.containsKey('sd')) {
      game = CarromGame.fromMap(room.state);
    } else {
      final fresh = CarromGame.start(
        players.map((player) => player.seat),
        target: rules.target,
      );
      game = last == null ? fresh : fresh.updated(last);
    }
    return CarromState(
      rules: rules,
      game: game,
      pieces: switch (room.state['pos'] ?? last?['board']) {
        final List<dynamic> pieces => CarromBoard.readPieces(pieces),
        _ => CarromBoard.rack,
      },
      turn: room.turnSeat,
      from: (room.state['f'] as num?)?.toInt() ?? 0,
      seats: [
        for (final RoomPlayer(:seat, :score, :state) in players)
          CarromSeat(
            seat: seat,
            score: score,
            lines: [
              for (final line in state['results'] as List? ?? const <Object?>[])
                CarromLine.fromMap((line! as Map).cast()),
            ],
          ),
      ],
    );
  }

  @override
  RoomSnapshot write(CarromState state, RoomSnapshot snapshot) =>
      snapshot.copyWith(
        room: snapshot.room.copyWith(
          turnSeat: state.turn,
          status: state.turn == null ? RoomStatus.finished : RoomStatus.playing,
          state: {
            ...state.game.toMap(),
            'pos': CarromBoard.writePieces(state.pieces),
            'f': state.from,
          },
        ),
        players: [
          for (final player in snapshot.players)
            switch (state.seats.where((one) => one.seat == player.seat)) {
              Iterable(isEmpty: true) => player,
              Iterable(first: final seat) => player.copyWith(
                score: seat.score,
                state: {
                  'results': [for (final line in seat.lines) line.toMap()],
                },
              ),
            },
        ],
      );

  @override
  CarromStroke? readMove(Map<String, Object?> data) =>
      CarromStroke.tryParse(data);

  /// [shot] by whose turn it is, with all it does. [run] when the phone has
  /// played it out already.
  CarromStroke strokeOf(CarromState state, CarromShot shot, {CarromRun? run}) =>
      CarromStroke.of(
        shot,
        game: state.game,
        pieces: state.pieces,
        seat: state.turn!,
        seats: state.order,
        from: state.from,
        run: run,
      );

  /// The turn goes on without a shot.
  CarromStroke passOf(CarromState state) => CarromStroke.passed(
    game: state.game,
    pieces: state.pieces,
    seat: state.turn!,
    seats: state.order,
  );

  @override
  bool allows(CarromState state, CarromStroke move) =>
      _problem(state, move) == null;

  /// Why [move] can't be played, for developers. Null when it can.
  static String? _problem(CarromState state, CarromStroke move) {
    if (state.turn == null) return 'the game is over';
    final shot = move.shot;
    if (shot == null) return null;
    final side = state.game.sideOf(state.turn!);
    final (x, y) = CarromBoard.seenFrom(shot.x, shot.y, side);
    if ((y - CarromBoard.baseline).abs() > 1 ||
        x < CarromBoard.baselineStart - 1 ||
        x > CarromBoard.baselineEnd + 1) {
      return 'the striker is not on the baseline';
    }
    if (shot.speed > CarromShot.fastest + 1) return 'too hard';
    if (!shot.isForwardFrom(side)) return 'not up the board';
    if (CarromBoard.isTaken(state.pieces, shot.x, shot.y)) {
      return 'the striker is on a piece';
    }
    return null;
  }

  @override
  CarromStroke choose(
    CarromState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) => strokeOf(state, CarromBrain(state, random, level).choose());

  @override
  CarromStroke standIn(CarromState state, Random random) => passOf(state);

  @override
  CarromState passOn(CarromState state) => record(state, passOf(state)).state;

  @override
  Played<CarromState> play(CarromState state, CarromStroke move) {
    final problem = _problem(state, move);
    if (problem != null) throw IllegalMove(problem);
    return record(state, move);
  }

  /// [move] as someone already played it, wherever the striker lay. The web
  /// app and the server let it start on a piece.
  Played<CarromState> record(CarromState state, CarromStroke move) {
    final CarromState(:game, turn: seat!, :order) = state;
    final isPass = move.shot == null;
    final (game: after, :verdict, :left) = isPass
        ? CarromRulebook.pass(game, seat, order)
        : CarromRulebook.stroke(game, seat, move.facts, order);
    final there = {for (final piece in move.board) piece.id};
    if (there.length != left.length || !there.containsAll(left)) {
      throw const IllegalMove('the board does not fit the rules');
    }
    final turn = isPass
        ? CarromTurn(isPass: true, queen: verdict.queen)
        : CarromTurn(
            pocketed: move.facts.pocketed.map(CarromColor.of).toList(),
            number: game.number,
            foul: verdict.foul,
            illegal: verdict.illegal,
            queen: verdict.queen,
            isNoBreak: verdict.isNoBreak,
          );
    final won = verdict.winner == null
        ? null
        : CarromBoardLine(
            number: game.number,
            points: verdict.points,
            hasQueen: verdict.queenPoints > 0,
          );
    return Played(
      CarromState(
        rules: state.rules,
        game: after,
        pieces: verdict.isNewBoard ? CarromBoard.rack : move.board,
        turn: verdict.next,
        from: state.from + 1,
        seats: [
          for (final one in state.seats)
            one.after(
              score: after.pointsOf(after.teamOf(one.seat)),
              turn: one.seat == seat ? turn : null,
              won: after.teamOf(one.seat) == verdict.winner ? won : null,
            ),
        ],
      ),
      CarromEvent(
        stroke: move,
        before: state.pieces,
        number: game.number,
        verdict: verdict,
        game: after,
        isAuto: isPass,
      ).toMap(),
    );
  }
}
