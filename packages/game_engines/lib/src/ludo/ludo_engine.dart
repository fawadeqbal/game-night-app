import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/ludo/ludo_brain.dart';
import 'package:gn_game_engines/src/ludo/ludo_event.dart';
import 'package:gn_game_engines/src/ludo/ludo_state.dart';
import 'package:gn_game_engines/src/ludo/ludo_track.dart';

/// Ludo for two to four, or for two teams with partners across.
///
/// A turn is a [LudoRoll] and then a [LudoPick] of the piece that goes. A six
/// brings a piece out. A six, sending a piece back and bringing one home each
/// give another roll, but the third six in a row doesn't count and ends the
/// turn. Nobody is sent back from a safe square, or by their partner. Whose
/// pieces are all home moves their partner's. The first side with every piece
/// home wins, and that ends the game.
final class LudoEngine implements GameEngine<LudoState, LudoMove> {
  const LudoEngine();

  /// With this many sixes in a row the turn is over.
  static const _mostSixes = 3;

  @override
  GameKind get kind => GameKind.ludo;

  @override
  LudoState start(GameRules rules, int players, {int round = 1}) => LudoState(
    rules: rules as LudoRules,
    turn: (round - 1) % players,
    seats: [
      for (final (seat, corner) in LudoTrack.cornersFor(players).indexed)
        LudoSeat(seat: seat, corner: corner, pieces: _fresh(rules)),
    ],
  );

  static List<int> _fresh(LudoRules rules) =>
      List.filled(rules.pieces, LudoTrack.yard);

  @override
  LudoState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players) = snapshot;
    final rules = room.rules as LudoRules;
    final corners = LudoTrack.cornersFor(players.length);
    // What someone rolled goes with them when they leave.
    final isRolling =
        room.turnSeat != null && room.state['by'] == room.turnSeat;
    return LudoState(
      rules: rules,
      turn: room.turnSeat,
      die: isRolling ? (room.state['die'] as num?)?.toInt() : null,
      sixes: isRolling ? (room.state['sixes'] as num?)?.toInt() ?? 0 : 0,
      winner: (room.state['win'] as num?)?.toInt(),
      seats: [
        for (final (at, RoomPlayer(:seat, :score, :state)) in players.indexed)
          LudoSeat(
            seat: seat,
            score: score,
            corner: (state['corner'] as num?)?.toInt() ?? corners[at],
            pieces: switch (state['pos']) {
              final List<dynamic> steps => [
                for (final step in steps) (step as num).toInt(),
              ],
              _ => _fresh(rules),
            },
            tally: switch (state['results']) {
              [final Map<dynamic, dynamic> tally, ...] => LudoTally.fromMap(
                tally.cast(),
              ),
              _ => const LudoTally(),
            },
          ),
      ],
    );
  }

  @override
  RoomSnapshot write(LudoState state, RoomSnapshot snapshot) {
    final places = state.places;
    return snapshot.copyWith(
      room: snapshot.room.copyWith(
        turnSeat: state.turn,
        status: state.turn == null ? RoomStatus.finished : RoomStatus.playing,
        state: {
          'by': ?state.turn,
          'die': ?state.die,
          if (state.sixes > 0) 'sixes': state.sixes,
          'win': ?state.winner,
        },
      ),
      players: [
        for (final player in snapshot.players)
          switch (state.at(player.seat)) {
            null => player,
            final seat => player.copyWith(
              score: seat.score,
              state: {
                'corner': seat.corner,
                'pos': seat.pieces,
                'results': [seat.tally.toMap()],
                'place': ?places?[seat.seat],
              },
            ),
          },
      ],
    );
  }

  @override
  LudoMove? readMove(Map<String, Object?> data) => switch (data) {
    {'mv': final num piece} => LudoPick(piece.toInt()),
    {'dice': [final num face, ...]} => LudoRoll(face.toInt()),
    _ => null,
  };

  @override
  bool allows(LudoState state, LudoMove move) =>
      state.turn != null &&
      switch (move) {
        LudoRoll(:final face) => state.die == null && face >= 1 && face <= 6,
        LudoPick(:final piece) => state.choices.contains(piece),
      };

  @override
  LudoMove choose(
    LudoState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) => state.die == null
      ? LudoRoll(1 + random.nextInt(6))
      : LudoPick(
          LudoBrain(random, level).best(state, {
            for (final piece in state.choices)
              piece: play(state, LudoPick(piece)).state,
          }),
        );

  @override
  LudoMove standIn(LudoState state, Random random) => choose(state, random);

  /// A side that is left alone has won.
  @override
  LudoState passOn(LudoState state) {
    final LudoState(:rules, :seats, :turn) = state;
    final sides = seats.map(state.sideOf).toSet();
    if (turn == null || sides.isEmpty) return state;
    final isAlone = sides.length == 1;
    return LudoState(
      rules: rules,
      seats: _scored(state, seats),
      turn: isAlone ? null : _next(seats, turn),
      winner: isAlone ? sides.single : null,
    );
  }

  @override
  Played<LudoState> play(LudoState state, LudoMove move) {
    if (!allows(state, move)) {
      throw IllegalMove('$move on the turn of ${state.turn}');
    }
    return switch (move) {
      LudoRoll(:final face) => _roll(state, face),
      LudoPick(:final piece) => _go(state, piece),
    };
  }

  static Played<LudoState> _roll(LudoState state, int face) {
    final LudoState(:rules, turn: seat!) = state;
    final isSix = face == 6;
    final sixes = isSix ? state.sixes + 1 : 0;
    final isVoid = sixes == _mostSixes;
    final choices = isVoid ? const <int>[] : state.choicesFor(face);
    final rollsAgain = isSix && !isVoid && choices.isEmpty;
    final isTheirs = choices.isNotEmpty || rollsAgain;
    final seats = [
      for (final one in state.seats)
        one.seat == seat
            ? one.copyWith(
                tally: one.tally.plus(rolls: 1, sixes: isSix ? 1 : 0),
              )
            : one,
    ];
    return Played(
      LudoState(
        rules: rules,
        seats: seats,
        turn: isTheirs ? seat : _next(seats, seat),
        die: choices.isEmpty ? null : face,
        sixes: isTheirs ? sixes : 0,
      ),
      LudoRolled(
        face: face,
        choices: choices,
        isVoid: isVoid,
        rollsAgain: rollsAgain,
      ).toMap(),
    );
  }

  static Played<LudoState> _go(LudoState state, int piece) {
    final LudoState(:rules, turn: seat!, die: face!, mover: mover!) = state;
    final from = mover.pieces[piece];
    final to = LudoTrack.after(from, face)!;
    final captures = _landedOn(state, mover, to);
    final moved = _scored(state, [
      for (final one in state.seats)
        one.copyWith(
          pieces: [
            for (final (at, step) in one.pieces.indexed)
              if (one.seat == mover.seat && at == piece)
                to
              else if (captures.any((c) => c.seat == one.seat && c.piece == at))
                LudoTrack.yard
              else
                step,
          ],
          tally: one.tally.plus(
            captures: one.seat == seat ? captures.length : 0,
            lost: captures.where((c) => c.seat == one.seat).length,
          ),
        ),
    ]);
    final side = state.sideOf(mover);
    final isEnd = moved
        .where((one) => state.sideOf(one) == side)
        .every((one) => one.isDone);
    final rollsAgain =
        !isEnd && (face == 6 || captures.isNotEmpty || to == LudoTrack.home);
    return Played(
      LudoState(
        rules: rules,
        seats: moved,
        turn: isEnd
            ? null
            : rollsAgain
            ? seat
            : _next(moved, seat),
        sixes: rollsAgain ? state.sixes : 0,
        winner: isEnd ? side : null,
      ),
      LudoMoved(
        face: face,
        rollsAgain: rollsAgain,
        seat: mover.seat,
        piece: piece,
        from: from,
        to: to,
        captures: captures,
        isEnd: isEnd,
      ).toMap(),
    );
  }

  /// The pieces a piece of [mover] sends back when it lands on [step].
  static List<LudoCapture> _landedOn(
    LudoState state,
    LudoSeat mover,
    int step,
  ) {
    if (LudoTrack.isSafe(mover.corner, step)) return const [];
    final square = LudoTrack.squareOf(mover.corner, step);
    return [
      for (final one in state.seats)
        if (!state.areTogether(one, mover))
          for (final (piece, at) in one.pieces.indexed)
            if (LudoTrack.squareOf(one.corner, at) == square)
              (seat: one.seat, piece: piece, step: at),
    ];
  }

  /// Every side starts with the same number of pieces to bring home. When a
  /// partner leaves, theirs don't have to come any more.
  static List<LudoSeat> _scored(LudoState state, List<LudoSeat> seats) {
    final full = state.rules.pieces * (state.rules.teams ? 2 : 1);
    int leftOf(LudoSeat one) => one.pieces.length - one.home;
    return [
      for (final one in seats)
        one.copyWith(
          score:
              full -
              seats
                  .where((other) => state.areTogether(one, other))
                  .fold(0, (sum, other) => sum + leftOf(other)),
        ),
    ];
  }

  static int _next(List<LudoSeat> seats, int seat) => seats
      .firstWhere((one) => one.seat > seat, orElse: () => seats.first)
      .seat;
}
