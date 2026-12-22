import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/double_six/double_six_roll.dart';
import 'package:gn_game_engines/src/double_six/double_six_state.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// Double six dice, by the rules of the server's `roll_for`.
///
/// Everyone gets the same number of rolls, in seat order. A double six throws
/// again and adds up; the third in a row cancels the roll. The first player
/// sets the target and the rest chase the highest score so far. Only the last
/// player stops on passing it. Level at the top is a super over: one more roll
/// each until someone is ahead.
final class DoubleSixEngine implements GameEngine<DoubleSixState, Dice> {
  const DoubleSixEngine();

  static const _sixesToCancel = 3;

  @override
  GameKind get kind => GameKind.doubleSix;

  @override
  DoubleSixState start(GameRules rules, int players, {int round = 1}) =>
      DoubleSixState(
        rules: rules as DoubleSixRules,
        seats: [
          for (var seat = 0; seat < players; seat++) DoubleSixSeat(seat: seat),
        ],
        turn: 0,
      );

  @override
  DoubleSixState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players) = snapshot;
    return DoubleSixState(
      rules: room.rules as DoubleSixRules,
      turn: room.turnSeat,
      chain: chainFrom(room.state['chain']),
      superOver: (room.state['so'] as num?)?.toInt() ?? 0,
      tied: [
        for (final seat in room.state['tied'] as List? ?? const <Object?>[])
          (seat as num).toInt(),
      ],
      seats: [
        for (final player in players)
          DoubleSixSeat(
            seat: player.seat,
            score: player.score,
            results: [
              for (final result
                  in player.state['results'] as List? ?? const <Object?>[])
                DiceResult.fromMap((result as Map).cast()),
            ],
          ),
      ],
    );
  }

  @override
  RoomSnapshot write(
    DoubleSixState state,
    RoomSnapshot snapshot,
  ) => snapshot.copyWith(
    room: snapshot.room.copyWith(
      turnSeat: state.turn,
      status: state.turn == null ? RoomStatus.finished : RoomStatus.playing,
      state: {
        if (state.superOver > 0) ...{'so': state.superOver, 'tied': state.tied},
        if (state.chain.isNotEmpty) 'chain': state.chain,
      },
    ),
    players: [
      for (final player in snapshot.players)
        if (state.at(player.seat) case final seat?)
          player.copyWith(
            score: seat.score,
            state: {
              'results': [for (final one in seat.results) one.toMap()],
            },
          )
        else
          player,
    ],
  );

  @override
  Dice? readMove(Map<String, Object?> data) => switch (data['dice']) {
    final List<Object?> dice => chainFrom([dice]).single,
    _ => null,
  };

  @override
  bool allows(DoubleSixState state, Dice move) =>
      state.turn != null &&
      move.length == state.rules.dice &&
      move.every((face) => face >= 1 && face <= 6);

  @override
  Dice choose(
    DoubleSixState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) => [
    for (var die = 0; die < state.rules.dice; die++) 1 + random.nextInt(6),
  ];

  @override
  Dice standIn(DoubleSixState state, Random random) => choose(state, random);

  @override
  DoubleSixState passOn(DoubleSixState state) => _next(state);

  @override
  Played<DoubleSixState> play(DoubleSixState state, Dice move) {
    if (!allows(state, move)) {
      throw IllegalMove('$move on the turn of ${state.turn}');
    }
    final chase = state.chase!;
    final chain = [...state.chain, move];
    final outcome = !move.isAllSixes
        ? DiceOutcome.result
        : chain.length < _sixesToCancel
        ? DiceOutcome.again
        : DiceOutcome.cancel;
    final value = switch (outcome) {
      DiceOutcome.again => null,
      DiceOutcome.cancel => 0,
      DiceOutcome.result =>
        chain.expand((dice) => dice).reduce((a, b) => a + b),
    };
    var player = state.at(state.turn)!;
    if (value != null) {
      player = player.plus(
        DiceResult(
          throws: chain,
          value: value,
          isCancelled: outcome == DiceOutcome.cancel,
          superOver: state.superOver,
        ),
      );
    }
    final isSuperOver = state.superOver > 0;
    final hasPassed =
        value != null && chase.target != null && player.score > chase.target!;
    final isTurnOver =
        value != null &&
        (isSuperOver ||
            (hasPassed && chase.isLast) ||
            player.used >= state.rules.results);
    final left = isSuperOver
        ? (isTurnOver ? 0 : 1)
        : max(state.rules.results - player.used, 0);
    final after = DoubleSixState(
      rules: state.rules,
      seats: [
        for (final one in state.seats) one.seat == player.seat ? player : one,
      ],
      turn: state.turn,
      chain: value == null ? chain : const [],
      superOver: state.superOver,
      tied: state.tied,
    );
    return Played(
      isTurnOver ? _next(after) : after,
      DoubleSixRoll(
        dice: move,
        outcome: outcome,
        value: value,
        chain: chain,
        done: player.results.length,
        target: state.rules.results,
        chase: chase.target,
        score: player.score,
        hasPassed: hasPassed,
        isLast: chase.isLast,
        left: left,
        superOver: state.superOver,
      ).toMap(),
    );
  }

  /// The turn after this one, a super over, or the end.
  DoubleSixState _next(DoubleSixState state) {
    DoubleSixState turn(int? seat, {int? superOver, List<int>? tied}) =>
        DoubleSixState(
          rules: state.rules,
          seats: state.seats,
          turn: seat,
          superOver: superOver ?? state.superOver,
          tied: tied ?? state.tied,
        );
    final next = state.seats
        .where(
          (one) =>
              one.seat > state.turn! &&
              (state.superOver == 0 || state.tied.contains(one.seat)),
        )
        .firstOrNull;
    if (next != null) return turn(next.seat);
    final top = [
      for (final one in state.seats)
        if (one.score == state.topScore) one.seat,
    ];
    return top.length > 1
        ? turn(top.first, superOver: state.superOver + 1, tied: top)
        : turn(null, superOver: 0, tied: const []);
  }
}
