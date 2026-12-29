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
import 'package:gn_game_engines/src/carrom/carrom_verdict.dart';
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
    final seats = [for (var seat = 0; seat < players; seat++) seat];
    return _opening(
      rules as CarromRules,
      CarromGame.start(seats, target: rules.target, round: round),
      CarromBoard.rack,
    );
  }

  static CarromState _opening(
    CarromRules rules,
    CarromGame game,
    List<CarromPiece> rack,
  ) => CarromState(
    rules: rules,
    game: game,
    pieces: rack,
    seats: [for (final seat in game.teams.keys) CarromSeat(seat: seat)],
    turn: game.breaker,
  );

  /// How a game that is played back began: [breaker] of [seats] broke. [isOld]
  /// when it is from before the official laws.
  CarromState openingOf(
    CarromRules rules,
    Iterable<int> seats, {
    required int breaker,
    required bool isOld,
  }) {
    final order = [...seats]..sort();
    return _opening(
      rules,
      CarromGame.start(
        order,
        target: rules.target,
        round: order.indexOf(breaker) + 1,
      ),
      isOld ? CarromBoard.oldRack : CarromBoard.rack,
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
    if (shot.speed < 1) return 'not a shot';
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
    return _played(state, move, after, verdict, CarromBoard.rack);
  }

  /// A turn of a kept game, by its event [data]. What came of it is taken as
  /// it was told then, because the laws have changed since.
  Played<CarromState> retell(CarromState state, Map<String, Object?> data) {
    final move = readMove(data);
    if (move == null || data['next'] == null) {
      return record(state, move ?? passOf(state));
    }
    final game = state.game;
    final verdict = CarromVerdict.fromMap(data);
    final isMissedBreak = verdict.isNoBreak || move.shot == null;
    final told = game
        .copyWith(
          hasBroken: game.hasBroken || !isMissedBreak,
          breakTries: verdict.isNoBreak && verdict.shootsAgain
              ? game.breakTries + 1
              : 0,
          pieces: [for (final piece in move.board) piece.id]..sort(),
          queenWith: verdict.queen == CarromQueen.back ? CarromGame.none : null,
          streak: verdict.shootsAgain ? game.streak + 1 : 0,
        )
        .updated(data);
    return _played(
      state,
      move,
      verdict.isNewBoard ? told.withNewBoard(verdict.next!) : told,
      verdict,
      CarromEvent.hasLaw(data) ? CarromBoard.rack : CarromBoard.oldRack,
    );
  }

  /// [state] after [move], with the pieces as in [rack] when there is a new
  /// board.
  static Played<CarromState> _played(
    CarromState state,
    CarromStroke move,
    CarromGame after,
    CarromVerdict verdict,
    List<CarromPiece> rack,
  ) {
    final CarromState(:game, turn: seat) = state;
    final isPass = move.shot == null;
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
        pieces: verdict.isNewBoard ? rack : move.board,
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
