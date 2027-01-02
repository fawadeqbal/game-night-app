import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/archery/archery_brain.dart';
import 'package:gn_game_engines/src/archery/archery_event.dart';
import 'package:gn_game_engines/src/archery/archery_flight.dart';
import 'package:gn_game_engines/src/archery/archery_state.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// What a player does on their turn, and the air that the next arrow gets when
/// this one was the last of its kind. That part is down to chance, so it is in
/// the move and never in the rules.
final class ArcheryMove {
  const ArcheryMove(this.shot, {this.next});

  /// Null when the time ran out.
  final ArcheryShot? shot;
  final ArcheryAir? next;
}

/// Archery, by the rules of the server's `archery_play`.
///
/// Everyone shoots one arrow in turn, three times round. Then the target moves
/// further back. Each arrow gives 10 points in the middle down to 1 at the
/// edge, and the most points win. Equals in the first place shoot one more
/// arrow each, and the one closest to the middle wins.
final class ArcheryEngine
    implements
        GameEngine<ArcheryState, ArcheryMove>,
        DealtEngine<ArcheryState> {
  const ArcheryEngine();

  @override
  GameKind get kind => GameKind.archery;

  /// The strongest wind in tenths of metres a second. What is further away is
  /// moved much more by the same wind.
  static int strongest({required bool isFar}) => isFar ? 18 : 30;

  /// New air for an arrow. Within a round the wind only changes a little from
  /// [before].
  static ArcheryAir airFor(
    ArcheryRules rules,
    Random random, {
    ArcheryAir? before,
  }) {
    final most = strongest(isFar: rules.isFar);
    final across = before == null
        ? random.nextInt(most * 2 + 1) - most
        : (before.wind.across + random.nextInt(13) - 6).clamp(-most, most);
    return ArcheryAir(
      seed: 1 + random.nextInt(2147483000),
      wind: ArcheryWind(across, random.nextInt(21) - 10),
    );
  }

  /// Its air is still. The referee gives the real one with [deal].
  @override
  ArcheryState start(GameRules rules, int players, {int round = 1}) {
    final first = (round - 1) % players;
    return ArcheryState(
      rules: rules as ArcheryRules,
      seats: [
        for (var seat = 0; seat < players; seat++) ArcherySeat(seat: seat),
      ],
      round: 1,
      arrow: 1,
      first: first,
      turn: first,
      air: const ArcheryAir(seed: 1, wind: ArcheryWind(0)),
    );
  }

  @override
  ArcheryState deal(ArcheryState state, Random random) =>
      _with(state, turn: state.turn, air: airFor(state.rules, random));

  /// The server empties the room when a game ends, so what is over is read
  /// from everyone's arrows.
  @override
  ArcheryState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players, :lastMove) = snapshot;
    final rules = room.rules as ArcheryRules;
    final state = room.state;
    final last = lastMove?.round == room.round ? lastMove?.data : null;
    int number(String key, int fallback) =>
        ((state[key] ?? last?['${key}2']) as num?)?.toInt() ?? fallback;
    final seats = [
      for (final RoomPlayer(:seat, state: own) in players)
        ArcherySeat(
          seat: seat,
          arrows: [
            for (final one in own['results'] as List? ?? const <Object?>[])
              ArcheryArrow.fromMap((one! as Map).cast()),
          ],
        ),
    ];
    final winners = [
      for (final player in players)
        if ((player.state['place'] as num?)?.toInt() == 1) player.seat,
    ];
    return ArcheryState(
      rules: rules,
      seats: seats,
      round: state['r'] == null && room.turnSeat == null
          ? rules.rounds
          : number('r', 1),
      arrow: number('a', 1),
      first: number('f', 0),
      turn: room.turnSeat,
      air: ArcheryAir.fromMap(state['seed'] == null ? last ?? state : state),
      deciders: [
        for (final seat in state['so'] as List? ?? const <Object?>[])
          (seat! as num).toInt(),
      ],
      winner: room.turnSeat == null && winners.length == 1
          ? winners.single
          : null,
    );
  }

  @override
  RoomSnapshot write(ArcheryState state, RoomSnapshot snapshot) {
    final places = state.places;
    return snapshot.copyWith(
      room: snapshot.room.copyWith(
        turnSeat: state.turn,
        status: state.turn == null ? RoomStatus.finished : RoomStatus.playing,
        state: {
          'r': state.round,
          'a': state.arrow,
          'f': state.first,
          if (state.isDeciding) 'so': state.deciders,
          ...state.air.toMap(),
        },
      ),
      players: [
        for (final player in snapshot.players)
          switch (state.at(player.seat)) {
            null => player,
            final seat => player.copyWith(
              score: seat.score,
              state: {
                'results': [for (final one in seat.arrows) one.toMap()],
                'place': ?places?[player.seat],
              },
            ),
          },
      ],
    );
  }

  @override
  ArcheryMove? readMove(Map<String, Object?> data) {
    if (data['auto'] != true && data['mv'] == null) return null;
    return ArcheryMove(
      ArcheryEvent.shotIn(data),
      next: switch (data['next']) {
        final Map<Object?, Object?> air => ArcheryAir.fromMap(air.cast()),
        _ => null,
      },
    );
  }

  @override
  bool allows(ArcheryState state, ArcheryMove move) =>
      state.turn != null && (move.shot?.isPossible ?? true);

  @override
  ArcheryMove choose(
    ArcheryState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) => ArcheryMove(
    ArcheryBrain(random, level).choose(state),
    next: nextAir(state, random),
  );

  /// The air that goes with a move in [state].
  static ArcheryAir nextAir(ArcheryState state, Random random) => airFor(
    state.rules,
    random,
    before: state.arrow < ArcheryState.arrowsInRound || state.isDeciding
        ? state.air
        : null,
  );

  @override
  ArcheryMove standIn(ArcheryState state, Random random) =>
      ArcheryMove(null, next: nextAir(state, random));

  /// Who has just left isn't in [state] any more. The others go on from them.
  @override
  ArcheryState passOn(ArcheryState state) =>
      _after(state, from: state.turn ?? state.first, next: null);

  /// What [shot] comes to in [state]. Null is a turn without one.
  static ArcheryEvent eventOf(ArcheryState state, ArcheryShot? shot) {
    final target = state.target;
    final flight = shot == null
        ? null
        : ArcheryFlight.of(
            shot,
            target: target,
            wind: state.air.wind,
            seed: state.air.seed,
          );
    return ArcheryEvent(
      shot: shot,
      air: state.air,
      number: state.arrow,
      arrow: ArcheryArrow(
        round: state.round,
        distance: target.distance,
        points: flight?.points ?? 0,
        isInner: flight?.isInnerTen ?? false,
        x: flight?.x,
        z: flight?.z,
        isAuto: shot == null,
        isDecider: state.isDeciding,
      ),
    );
  }

  @override
  Played<ArcheryState> play(ArcheryState state, ArcheryMove move) {
    if (!allows(state, move)) throw const IllegalMove('not a shot');
    final turn = state.turn!;
    final event = eventOf(state, move.shot);
    final shotNow = ArcheryState(
      rules: state.rules,
      round: state.round,
      arrow: state.arrow,
      first: state.first,
      air: state.air,
      turn: turn,
      deciders: state.deciders,
      seats: [
        for (final one in state.seats)
          one.seat == turn
              ? ArcherySeat(seat: turn, arrows: [...one.arrows, event.arrow])
              : one,
      ],
    );
    final after = _after(shotNow, from: turn, next: move.next);
    return Played(after, {
      ...event.toMap(),
      'next': after.air.toMap(),
      'r2': after.round,
      'a2': after.arrow,
      'f2': after.first,
    });
  }

  /// Who shoots next, and at what, once the seat [from] is done.
  static ArcheryState _after(
    ArcheryState state, {
    required int from,
    required ArcheryAir? next,
  }) {
    final seats = [for (final one in state.seats) one.seat]..sort();
    if (seats.isEmpty) return _with(state, turn: null);
    final air = next ?? state.air;
    final here = state.isDeciding
        ? [
            for (final seat in state.deciders)
              if (seats.contains(seat)) seat,
          ]
        : seats;
    int shotBy(int seat) {
      final arrows = state.at(seat)!.arrows;
      return state.isDeciding
          ? arrows.where((one) => one.isDecider).length
          : state.at(seat)!.inRound(state.round).length;
    }

    // The last one left of equals has won.
    if (state.isDeciding && here.length < 2) {
      return _with(state, turn: null, winner: here.firstOrNull);
    }
    // Whoever comes after the last one and hasn't shot this arrow yet.
    final order = [
      ...here.where((seat) => seat > from),
      ...here.where((seat) => seat <= from),
    ];
    for (final seat in order) {
      if (shotBy(seat) < state.arrow) return _with(state, turn: seat);
    }
    final first = _from(here, state.first);
    if (state.isDeciding) return _decided(state, here, first, air);
    if (state.arrow < ArcheryState.arrowsInRound) {
      return _with(state, turn: first, arrow: state.arrow + 1, air: air);
    }
    if (state.round < state.rules.rounds) {
      // Everyone begins a round in turn.
      final begins = _from(seats, state.first + 1);
      return _with(
        state,
        turn: begins,
        first: begins,
        round: state.round + 1,
        arrow: 1,
        air: air,
      );
    }
    final places = placesByScore(state.seats);
    final level = [
      for (final seat in seats)
        if (places[seat] == 1) seat,
    ];
    if (level.length < 2) return _with(state, turn: null);
    return _with(
      state,
      turn: _from(level, state.first),
      arrow: 1,
      air: air,
      deciders: level,
    );
  }

  /// After a try between equals.
  static ArcheryState _decided(
    ArcheryState state,
    List<int> here,
    int first,
    ArcheryAir air,
  ) {
    final off = {
      for (final seat in here) seat: state.at(seat)!.arrows.last.off,
    };
    final best = off.values.reduce(min);
    final closest = [
      for (final seat in here)
        if (off[seat] == best) seat,
    ];
    if (closest.length == 1 && best.isFinite) {
      return _with(state, turn: null, winner: closest.single);
    }
    if (state.arrow >= ArcheryState.mostTries) return _with(state, turn: null);
    return _with(state, turn: first, arrow: state.arrow + 1, air: air);
  }

  /// [seat] if it is one of [seats], or the next one that is.
  static int _from(List<int> seats, int seat) =>
      seats.firstWhere((one) => one >= seat, orElse: () => seats.first);

  static ArcheryState _with(
    ArcheryState state, {
    required int? turn,
    int? round,
    int? arrow,
    int? first,
    ArcheryAir? air,
    List<int>? deciders,
    int? winner,
  }) => ArcheryState(
    rules: state.rules,
    seats: state.seats,
    round: round ?? state.round,
    arrow: arrow ?? state.arrow,
    first: first ?? state.first,
    air: air ?? state.air,
    turn: turn,
    deciders: deciders ?? state.deciders,
    winner: winner,
  );
}
