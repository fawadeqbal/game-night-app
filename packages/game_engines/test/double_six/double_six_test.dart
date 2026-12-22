import 'dart:convert';
import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

const _engine = DoubleSixEngine();

/// Plays [faces], one number for each die, and returns every roll with the
/// seat that made it.
(DoubleSixState, List<(int, DoubleSixRoll)>) _play(
  int players,
  List<int> faces, {
  DoubleSixRules rules = const DoubleSixRules(results: 3),
}) {
  var state = _engine.start(rules, players);
  final rolls = <(int, DoubleSixRoll)>[];
  for (var i = 0; i < faces.length; i += rules.dice) {
    final seat = state.turn!;
    final played = _engine.play(state, faces.sublist(i, i + rules.dice));
    rolls.add((seat, DoubleSixRoll.fromMap(played.event)));
    state = played.state;
  }
  return (state, rolls);
}

List<DoubleSixRoll> _by(int seat, List<(int, DoubleSixRoll)> rolls) => [
  for (final (who, roll) in rolls)
    if (who == seat && roll.outcome != DiceOutcome.again) roll,
];

RoomSnapshot _room(DoubleSixState state, int players) => RoomSnapshot(
  room: Room(
    id: 'r',
    code: 'ABC234',
    game: GameKind.doubleSix,
    name: 'Dice',
    hostId: 'p0',
    rules: state.rules,
    status: RoomStatus.playing,
    kind: RoomKind.casual,
    round: 1,
    maxPlayers: players,
    updatedAt: DateTime(2026),
  ),
  players: [
    for (var seat = 0; seat < players; seat++)
      RoomPlayer(userId: 'p$seat', name: 'P$seat', seat: seat),
  ],
);

void main() {
  // The same games as the web's tests/double_six_chase.mjs.
  group('the chase', () {
    test('with 3 players, only the last one stops on passing', () {
      final (state, rolls) = _play(3, [
        ...[1, 2, 1, 2, 1, 2],
        ...[5, 5, 1, 2, 1, 2],
        ...[6, 5, 3, 3],
      ]);
      expect(_by(0, rolls), hasLength(3));
      final second = _by(1, rolls);
      expect(second, hasLength(3));
      expect(second.first.hasPassed, isTrue);
      expect(second.first.isLast, isFalse);
      expect(second.first.left, 2);
      expect(second.last.score, 16);
      final third = _by(2, rolls);
      expect(third, hasLength(2));
      expect(third.first.chase, 16);
      expect(third.last.hasPassed, isTrue);
      expect(third.last.isLast, isTrue);
      expect(state.turn, isNull);
      expect([for (final seat in state.seats) seat.score], [9, 16, 17]);
      expect(state.places, {0: 3, 1: 2, 2: 1});
    });

    test('with 2 players, the chaser stops at once', () {
      final (state, rolls) = _play(2, [1, 2, 1, 2, 1, 2, 5, 5]);
      expect(_by(1, rolls), hasLength(1));
      expect(state.places, {0: 2, 1: 1});
    });

    test('level at the top is a super over', () {
      final (state, rolls) = _play(4, [
        ...[1, 2, 1, 2, 1, 2],
        ...[5, 5, 1, 2, 1, 2],
        ...[1, 1, 1, 1, 1, 1],
        ...[6, 5, 1, 2, 1, 1],
        ...[1, 2, 3, 4],
      ]);
      expect(_by(2, rolls), hasLength(3));
      expect(_by(3, rolls)[2].score, 16);
      expect(_by(3, rolls).last.superOver, 1);
      expect(state.places, {0: 3, 1: 2, 2: 4, 3: 1});
      expect(state.at(3)!.score, 23);
      expect(state.at(3)!.used, 3);
    });

    test('a super over that is level again goes on, with those players', () {
      var (state, _) = _play(3, [
        1,
        1,
        3,
        4,
        3,
        4,
        2,
        2,
        2,
        2,
      ], rules: const DoubleSixRules(results: 1));
      expect(state.superOver, 2);
      expect(state.tied, [1, 2]);
      expect(state.turn, 1);
      expect(state.chase!.left, 1);
      state = _engine.play(state, [1, 1]).state;
      expect(state.chase!.need, 3);
      state = _engine.play(state, [2, 1]).state;
      expect(state.places, {0: 3, 1: 2, 2: 1});
    });
  });

  group('double sixes', () {
    test('add to the same roll', () {
      final (state, rolls) = _play(2, [6, 6, 6, 6, 6, 3]);
      expect(rolls.map((r) => r.$2.outcome), [
        DiceOutcome.again,
        DiceOutcome.again,
        DiceOutcome.result,
      ]);
      expect(rolls.last.$2.value, 33);
      expect(state.turn, 0);
      expect(state.at(0)!.used, 1);
    });

    test('three in a row cancel the roll, and it counts as used', () {
      final (state, rolls) = _play(2, [6, 6, 6, 6, 6, 6]);
      expect(rolls.last.$2.outcome, DiceOutcome.cancel);
      expect(rolls.last.$2.value, 0);
      expect(state.at(0)!.score, 0);
      expect(state.at(0)!.used, 1);
      expect(state.at(0)!.results.single.isCancelled, isTrue);
      expect(state.chain, isEmpty);
    });

    test('with one die, a six is enough', () {
      final (state, _) = _play(2, [
        6,
        6,
        4,
      ], rules: const DoubleSixRules(dice: 1, results: 2));
      expect(state.at(0)!.score, 16);
    });
  });

  test('what the player needs is always known', () {
    var (state, _) = _play(2, [5, 5]);
    expect(state.chase, (target: null, need: null, left: 2, isLast: false));
    (state, _) = _play(2, [5, 5, 1, 1, 1, 1, 2, 2]);
    expect(state.chase, (target: 14, need: 11, left: 2, isLast: true));
  });

  test('refuses dice that are not in the game, and moves after the end', () {
    final start = _engine.start(const DoubleSixRules(), 2);
    for (final dice in [
      [1],
      [0, 3],
      [7, 1],
      [1, 2, 3],
    ]) {
      expect(() => _engine.play(start, dice), throwsA(isA<IllegalMove>()));
    }
    final (over, _) = _play(2, [1, 2, 1, 2, 1, 2, 5, 5]);
    expect(() => _engine.play(over, [1, 2]), throwsA(isA<IllegalMove>()));
  });

  test('a game can be saved and read back after every throw', () {
    for (var seed = 0; seed < 200; seed++) {
      final random = Random(seed);
      final players = 2 + random.nextInt(3);
      var state = _engine.start(const DoubleSixRules(results: 2), players);
      var room = _room(state, players);
      var throws = 0;
      while (state.turn != null) {
        final dice = _engine.choose(state, random);
        final played = _engine.play(state, dice);
        // As it is on the server and in the phone's database.
        final event = jsonDecode(jsonEncode(played.event)) as Map;
        expect(_engine.readMove(event.cast()), dice);
        room = _engine.write(played.state, room);
        room = room.copyWith(
          room: room.room.copyWith(
            state: (jsonDecode(jsonEncode(room.room.state)) as Map).cast(),
          ),
          players: [
            for (final player in room.players)
              player.copyWith(
                state: (jsonDecode(jsonEncode(player.state)) as Map).cast(),
              ),
          ],
        );
        state = _engine.read(room);
        expect(state.turn, played.state.turn);
        expect(state.chain, played.state.chain);
        expect(state.superOver, played.state.superOver);
        expect(++throws, lessThan(200));
      }
      expect(room.room.status, RoomStatus.finished);
      expect(state.places!.values.where((place) => place == 1), hasLength(1));
    }
  });
}
