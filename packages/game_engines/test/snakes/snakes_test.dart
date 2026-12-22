import 'dart:convert';
import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

const _engine = SnakesEngine();
const _easy = SnakesRules(level: SnakesLevel.easy, exact: false);

/// Everyone on [squares], and the first to roll.
SnakesState _at(List<int> squares, {SnakesRules rules = _easy}) => SnakesState(
  rules: rules,
  turn: 0,
  seats: [
    for (final (seat, square) in squares.indexed)
      SnakesSeat(seat: seat, square: square),
  ],
);

/// Plays [faces] and returns every roll with the seat that made it.
(SnakesState, List<(int, SnakesRoll)>) _play(
  SnakesState state,
  List<int> faces,
) {
  final rolls = <(int, SnakesRoll)>[];
  for (final face in faces) {
    final seat = state.turn!;
    final played = _engine.play(state, face);
    rolls.add((seat, SnakesRoll.fromMap(played.event)));
    state = played.state;
  }
  return (state, rolls);
}

SnakesMove _move(int from, int face, SnakesRules rules) =>
    _play(_at([from, 0], rules: rules), [face]).$2.single.$2.move;

void main() {
  group('the board', () {
    test('has the same ladders on every level, and more snakes', () {
      expect(
        [
          for (final level in SnakesLevel.values)
            SnakesBoard.snakes(level).length,
        ],
        [3, 5, 8],
      );
      for (final level in SnakesLevel.values) {
        final snakes = SnakesBoard.snakes(level);
        expect(
          SnakesBoard.ladders.entries.every((e) => e.value > e.key),
          isTrue,
        );
        expect(snakes.entries.every((e) => e.value < e.key), isTrue);
        expect(snakes.keys.where(SnakesBoard.ladders.containsKey), isEmpty);
      }
    });

    test('sends a pawn up a ladder and down a snake', () {
      final up = _move(1, 1, _easy);
      expect((up.land, up.to, up.via), (2, 23, SnakesVia.ladder));
      final down = _move(16, 1, _easy);
      expect((down.land, down.to, down.via), (17, 7, SnakesVia.snake));
      expect(_move(48, 1, _easy).via, isNull);
      expect(_move(48, 1, const SnakesRules()).to, 11);
    });
  });

  group('the end', () {
    test('needs the exact roll, or any', () {
      final stays = _move(97, 5, const SnakesRules());
      expect((stays.isOver, stays.land, stays.to), (true, 97, 97));
      final (state, rolls) = _play(_at([97, 0]), [5]);
      expect(rolls.single.$2.move.to, 100);
      expect(state.places, {0: 1, 1: 2});
    });

    // The same games as the web's tests/snakes_places.mjs.
    const plain = SnakesRules(
      level: SnakesLevel.easy,
      exact: false,
      sixRollsAgain: false,
    );

    test('with 2 players is the first one home', () {
      final (state, rolls) = _play(_at([99, 50], rules: plain), [1]);
      expect(rolls.single.$2.place, 1);
      expect(rolls.single.$2.isEnd, isTrue);
      expect(state.turn, isNull);
    });

    test('with 3 players is when one is left', () {
      final (state, rolls) = _play(_at([99, 50, 99], rules: plain), [1, 1, 1]);
      expect([for (final (_, roll) in rolls) roll.place], [1, null, 2]);
      expect([for (final (_, roll) in rolls) roll.isEnd], [false, false, true]);
      expect(state.places, {0: 1, 2: 2, 1: 3});
    });

    test('with 4 players skips those who are home', () {
      final (state, rolls) = _play(_at([99, 10, 98, 99], rules: plain), [
        1,
        1,
        1,
        1,
        1,
        1,
      ]);
      expect([for (final (seat, _) in rolls) seat], [0, 1, 2, 3, 1, 2]);
      expect(state.places, {0: 1, 3: 2, 2: 3, 1: 4});
    });
  });

  group('a six', () {
    test('rolls again, but not the third in a row', () {
      final (state, rolls) = _play(_at([20, 0]), [6, 6, 6]);
      expect([for (final (seat, _) in rolls) seat], [0, 0, 0]);
      expect([for (final (_, r) in rolls) r.rollsAgain], [true, true, false]);
      expect([for (final (_, roll) in rolls) roll.sixes], [1, 2, 3]);
      expect((state.turn, state.sixes), (1, 0));
    });

    test('is just a six when the room says so', () {
      final (state, _) = _play(
        _at([20, 0], rules: const SnakesRules(sixRollsAgain: false)),
        [6],
      );
      expect(state.turn, 1);
    });

    test('that brings a pawn home passes the turn on', () {
      final (state, rolls) = _play(_at([94, 0, 0]), [6]);
      expect(rolls.single.$2.rollsAgain, isFalse);
      expect(state.turn, 1);
    });
  });

  test('only a face of the die is a move, and only while it goes on', () {
    final state = _at([0, 0]);
    expect(_engine.allows(state, 0), isFalse);
    expect(_engine.allows(state, 7), isFalse);
    expect(() => _engine.play(state, 7), throwsA(isA<IllegalMove>()));
    final (over, _) = _play(_at([99, 0]), [1]);
    expect(_engine.allows(over, 3), isFalse);
  });

  test('whole games are the same after every save, and always end', () {
    for (var seed = 0; seed < 60; seed++) {
      final random = Random(seed);
      final players = 2 + seed % 5;
      final rules = SnakesRules(
        level: SnakesLevel.values[seed % 3],
        exact: seed.isEven,
        sixRollsAgain: seed % 4 != 0,
      );
      var state = _engine.start(rules, players);
      var room = RoomSnapshot(
        room: Room(
          id: 'r',
          code: 'ABC234',
          game: GameKind.snakes,
          name: 'Snakes',
          hostId: 'p0',
          rules: rules,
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
      Map<String, Object?> saved(Map<String, Object?> map) =>
          (jsonDecode(jsonEncode(map)) as Map).cast();
      var rolls = 0;
      while (state.turn != null) {
        final played = _engine.play(state, _engine.choose(state, random));
        final event = saved(played.event);
        expect(SnakesRoll.fromMap(event).toMap(), played.event);
        expect(_engine.readMove(event), isNotNull);
        room = _engine.write(played.state, room);
        room = room.copyWith(
          room: room.room.copyWith(state: saved(room.room.state)),
          players: [
            for (final player in room.players)
              player.copyWith(state: saved(player.state)),
          ],
        );
        state = _engine.read(room);
        expect(state.turn, played.state.turn);
        expect(state.sixes, played.state.sixes);
        expect(
          [for (final one in state.seats) (one.square, one.place)],
          [for (final one in played.state.seats) (one.square, one.place)],
        );
        expect(++rolls, lessThan(5000));
      }
      expect(room.room.status, RoomStatus.finished);
      expect(state.places!.values.toList()..sort(), [
        for (var place = 1; place <= players; place++) place,
      ]);
    }
  });
}
