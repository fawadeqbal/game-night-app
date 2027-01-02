import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'archery_room.dart';

const _engine = ArcheryEngine();
const _still = ArcheryAir(seed: 1, wind: ArcheryWind(0));

/// Plays on with a shot that lands [off] millimetres beside the middle for
/// whoever has the turn.
ArcheryState _shoot(ArcheryState state, int Function(int seat) off) {
  var shot = const ArcheryShot(x: 0, y: 0, held: 1500);
  for (var i = 0; i < 3; i++) {
    final landed = ArcheryFlight.of(
      shot,
      target: state.target,
      wind: state.air.wind,
      seed: state.air.seed,
    );
    int by(int tenths) => (tenths * 100 / state.target.distance).round();
    shot = ArcheryShot(
      x: shot.x + by(off(state.turn!) * 10 - landed.x!),
      y: shot.y - by(landed.z!),
      held: 1500,
    );
  }
  return _engine.play(state, ArcheryMove(shot, next: _still)).state;
}

ArcheryState _start(ArcheryRules rules, int players, {int round = 1}) =>
    _engine.start(rules, players, round: round);

void main() {
  const quick = ArcheryRules(timer: 0);

  test('the target moves further back with every round', () {
    List<int> distances(ArcheryRules rules) => [
      for (var round = 1; round <= rules.rounds; round++)
        ArcheryState.distanceIn(rules, round),
    ];
    expect(distances(quick), [15, 25, 35]);
    expect(distances(const ArcheryRules(rounds: 6)), [10, 15, 20, 25, 30, 35]);
    expect(distances(const ArcheryRules(isFar: true)), [50, 70, 90]);
    expect(distances(const ArcheryRules(isFar: true, rounds: 6)), [
      40,
      50,
      60,
      70,
      80,
      90,
    ]);
  });

  test('one arrow each in turn, and another one begins each round', () {
    var state = _start(quick, 3);
    final order = <int>[];
    while (state.turn != null) {
      order.add(state.turn!);
      state = _shoot(state, (seat) => seat * 75);
    }
    expect(order.join(), '012012012120120120201201201');
    expect([for (final seat in state.seats) seat.score], [90, 72, 54]);
    expect(state.places, {0: 1, 1: 2, 2: 3});
    expect(_start(quick, 3, round: 2).turn, 1);
  });

  test('equals shoot one more, and the closest wins', () {
    var state = _start(quick, 3);
    for (var i = 0; i < 27; i++) {
      state = _shoot(state, (seat) => seat == 2 ? 400 : 0);
    }
    expect(state.deciders, [0, 1]);
    expect(state.turn, isNotNull);
    state = _shoot(_shoot(state, (_) => 50), (_) => 50);
    expect([state.arrow, state.turn == null], [2, false]);
    state = _shoot(_shoot(state, (seat) => seat * 30), (seat) => seat * 30);
    expect(state.turn, isNull);
    expect(state.places, {0: 1, 1: 2, 2: 3});
    expect([for (final seat in state.seats) seat.score], [90, 90, 0]);
  });

  test('after three tries just as close they share the first place', () {
    var state = _start(quick, 2);
    var arrows = 0;
    while (state.turn != null) {
      state = _shoot(state, (_) => 0);
      arrows++;
    }
    expect(arrows, 18 + 6);
    expect(state.places, {0: 1, 1: 1});
  });

  test('the last one left of equals has won', () {
    var state = _start(quick, 3);
    for (var i = 0; i < 27; i++) {
      state = _shoot(state, (seat) => seat == 2 ? 400 : 0);
    }
    final left = ArcheryState(
      rules: state.rules,
      seats: [
        for (final one in state.seats)
          if (one.seat != state.turn) one,
      ],
      round: state.round,
      arrow: state.arrow,
      first: state.first,
      air: state.air,
      turn: state.turn,
      deciders: state.deciders,
    );
    final after = _engine.passOn(left);
    expect(after.turn, isNull);
    expect(after.places!.values.where((place) => place == 1), hasLength(1));
  });

  test('no arrow when the time runs out', () {
    final state = _start(quick, 2);
    final played = _engine.play(state, _engine.standIn(state, Random(1)));
    expect(played.event['auto'], isTrue);
    expect([played.event['p'], played.event['x']], [0, null]);
    expect(played.state.turn, 1);
    expect(
      () => _engine.play(
        state,
        const ArcheryMove(ArcheryShot(x: 0, y: 0, held: 9999)),
      ),
      throwsA(isA<IllegalMove>()),
    );
  });

  test('everyone who shoots the same arrow has the same air', () {
    final random = Random(4);
    var state = _engine.deal(_start(const ArcheryRules(rounds: 6), 3), random);
    final airs = <(int, int), Set<String>>{};
    final winds = <int, List<int>>{};
    while (state.turn != null && !state.isDeciding) {
      airs
          .putIfAbsent((state.round, state.arrow), () => {})
          .add('${state.air.toMap()}');
      winds.putIfAbsent(state.round, () => []).add(state.air.wind.across);
      state = _engine.play(state, _engine.choose(state, random)).state;
    }
    expect(airs, hasLength(18));
    expect(airs.values.every((one) => one.length == 1), isTrue);
    // Within a round it only changes a little.
    for (final one in winds.values) {
      expect(one.reduce(max) - one.reduce(min), lessThanOrEqualTo(12));
      expect(one.every((wind) => wind.abs() <= 50), isTrue);
    }
  });

  test('a room keeps all of it', () {
    final random = Random(9);
    var room = archeryRoom(seats: 2, rules: quick);
    var state = _engine.deal(_start(quick, 2), random);
    while (state.turn != null) {
      room = _engine.write(state, room);
      final read = _engine.read(room);
      expect(_engine.write(read, room), room);
      expect(
        [read.round, read.arrow, read.turn],
        [state.round, state.arrow, state.turn],
      );
      state = _engine.play(read, _engine.choose(read, random)).state;
    }
    final over = _engine.read(_engine.write(state, room));
    expect(over.places, state.places);
  });

  test('a better computer shoots better', () {
    double mean(BotLevel level, {required bool isFar}) {
      final random = Random(7);
      var points = 0;
      var arrows = 0;
      for (var game = 0; game < 12; game++) {
        var state = _engine.deal(
          _start(ArcheryRules(isFar: isFar, timer: 0), 2),
          random,
        );
        while (state.turn != null) {
          final move = _engine.choose(state, random, level: level);
          expect(_engine.allows(state, move), isTrue);
          state = _engine.play(state, move).state;
        }
        points += state.seats.fold(0, (sum, one) => sum + one.score);
        arrows += 18;
      }
      return points / arrows;
    }

    for (final isFar in [false, true]) {
      final easy = mean(BotLevel.easy, isFar: isFar);
      final medium = mean(BotLevel.medium, isFar: isFar);
      final hard = mean(BotLevel.hard, isFar: isFar);
      expect(easy, inInclusiveRange(6, 7.6));
      expect(medium, inInclusiveRange(7.6, 8.8));
      expect(hard, inInclusiveRange(8.9, 9.7));
      expect(easy < medium && medium < hard, isTrue);
    }
  });
}
