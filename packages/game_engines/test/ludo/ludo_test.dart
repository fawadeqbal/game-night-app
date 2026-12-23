import 'dart:convert';
import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'ludo_room.dart';

const _engine = LudoEngine();
const _yard = LudoTrack.yard;
const _home = LudoTrack.home;
const _teams = LudoRules(teams: true);

/// Everyone's pieces, and the first to roll.
LudoState _at(List<List<int>> pieces, {LudoRules rules = const LudoRules()}) =>
    LudoState(
      rules: rules,
      turn: 0,
      seats: [
        for (final (seat, corner) in LudoTrack.cornersFor(
          pieces.length,
        ).indexed)
          LudoSeat(seat: seat, corner: corner, pieces: pieces[seat]),
      ],
    );

(LudoState, LudoRolled) _roll(LudoState state, int face) {
  final played = _engine.play(state, LudoRoll(face));
  return (played.state, LudoEvent.fromMap(played.event) as LudoRolled);
}

(LudoState, LudoMoved) _go(LudoState state, int face, int piece) {
  final played = _engine.play(_roll(state, face).$1, LudoPick(piece));
  return (played.state, LudoEvent.fromMap(played.event) as LudoMoved);
}

void main() {
  group('coming out', () {
    test('needs a six', () {
      final fresh = _engine.start(const LudoRules(), 4);
      for (var face = 1; face <= 5; face++) {
        final (state, rolled) = _roll(fresh, face);
        expect(rolled.choices, isEmpty);
        expect((state.turn, state.die), (1, null));
      }
      final (state, rolled) = _roll(fresh, 6);
      expect(rolled.choices, [0, 1, 2, 3]);
      expect((state.turn, state.die), (0, 6));
      final (after, moved) = _go(fresh, 6, 2);
      expect((moved.from, moved.to), (_yard, LudoTrack.start));
      expect(after.seats.first.pieces, [_yard, _yard, 0, _yard]);
    });
  });

  group('another roll', () {
    test('comes after a six', () {
      final (state, moved) = _go(
        _at([
          [3],
          [_yard],
        ]),
        6,
        0,
      );
      expect(moved.rollsAgain, isTrue);
      expect((state.turn, state.die, state.sixes), (0, null, 1));
      expect(
        _go(
          _at([
            [3],
            [_yard],
          ]),
          5,
          0,
        ).$1.turn,
        1,
      );
    });

    test('comes after sending someone back', () {
      // Seat 1 sits across, 26 squares on.
      final (state, moved) = _go(
        _at([
          [1],
          [30, 5],
        ]),
        3,
        0,
      );
      expect(moved.captures, [(seat: 1, piece: 0, step: 30)]);
      expect(state.seats[1].pieces, [_yard, 5]);
      expect((state.turn, state.sixes), (0, 0));
      expect(state.seats[0].tally.captures, 1);
      expect(state.seats[1].tally.lost, 1);
    });

    test('comes after a piece gets home', () {
      final (state, moved) = _go(
        _at([
          [54, 3],
          [_yard],
        ]),
        2,
        0,
      );
      expect(moved.to, _home);
      expect((state.turn, state.seats.first.home), (0, 1));
    });

    test('comes after a six that nobody can use', () {
      final (state, rolled) = _roll(
        _at([
          [54, 53],
          [_yard],
        ]),
        6,
      );
      expect(rolled.choices, isEmpty);
      expect(rolled.rollsAgain, isTrue);
      expect((state.turn, state.die, state.sixes), (0, null, 1));
    });

    test("doesn't come after the third six in a row", () {
      var state = _at([
        [0],
        [_yard],
      ]);
      state = _go(state, 6, 0).$1;
      state = _go(state, 6, 0).$1;
      final (after, rolled) = _roll(state, 6);
      expect(rolled.isVoid, isTrue);
      expect((after.turn, after.die, after.sixes), (1, null, 0));
      expect(after.seats.first.pieces, [12]);
      // Any other number in between starts the count again.
      var other = _go(
        _at([
          [0, 54],
          [_yard],
        ]),
        6,
        0,
      ).$1;
      other = _go(other, 2, 1).$1;
      expect((other.turn, other.sixes), (0, 0));
    });
  });

  group('landing on others', () {
    test('sends nobody back from a safe square', () {
      // The star of the first corner, and the start of the one across.
      for (final (mine, theirs) in [(8, 34), (26, 0)]) {
        final (state, moved) = _go(
          _at([
            [mine - 1],
            [theirs],
          ]),
          1,
          0,
        );
        expect(moved.captures, isEmpty);
        expect(state.seats[1].pieces, [theirs]);
      }
      final safe = [
        for (var square = 0; square < LudoTrack.squares; square++)
          if (LudoTrack.isSafeSquare(square)) square,
      ];
      expect(safe, [0, 8, 13, 21, 26, 34, 39, 47]);
    });

    test('sends two back at once, and nobody blocks the way', () {
      final (state, moved) = _go(
        _at([
          [1],
          [30, 30],
        ]),
        3,
        0,
      );
      expect(moved.captures, hasLength(2));
      expect(state.seats[1].pieces, [_yard, _yard]);
      expect(
        _go(
          _at([
            [1],
            [30, 30],
          ]),
          4,
          0,
        ).$2.captures,
        isEmpty,
      );
    });

    test('never sends a partner back', () {
      const none = [_yard, _yard, _yard, _yard];
      final pieces = [
        [1, ...none.skip(1)],
        none,
        [30, ...none.skip(1)],
        none,
      ];
      expect(_go(_at(pieces, rules: _teams), 3, 0).$2.captures, isEmpty);
      expect(_go(_at(pieces), 3, 0).$2.captures, hasLength(1));
    });
  });

  group('the end', () {
    test('needs the exact number', () {
      final (state, rolled) = _roll(
        _at([
          [53],
          [_yard],
        ]),
        4,
      );
      expect(rolled.choices, isEmpty);
      expect(state.turn, 1);
      expect(
        _go(
          _at([
            [53],
            [_yard],
          ]),
          3,
          0,
        ).$2.isEnd,
        isTrue,
      );
    });

    test('comes with the first player home, and the rest rank by distance', () {
      final (state, moved) = _go(
        _at([
          [55],
          [9],
          [40],
          [9],
        ]),
        1,
        0,
      );
      expect((moved.isEnd, moved.rollsAgain, state.turn), (true, false, null));
      expect(state.places, {0: 1, 2: 2, 1: 3, 3: 3});
      expect(_engine.allows(state, const LudoRoll(3)), isFalse);
    });

    test("waits for a partner's pieces, which then move too", () {
      const rules = LudoRules(teams: true, pieces: 2);
      var state = _at([
        [55, _home],
        [4, 5],
        [50, _home],
        [6, 7],
      ], rules: rules);
      final (home, moved) = _go(state, 1, 0);
      expect((moved.isEnd, home.turn), (false, 0));
      expect([for (final one in home.seats) one.score], [3, 0, 3, 0]);
      state = home;
      expect(state.mover!.seat, 2);
      expect(_roll(state, 6).$1.choices, [0]);
      final (over, last) = _go(state, 6, 0);
      expect((last.seat, last.isEnd, over.winner), (2, true, 0));
      expect(over.places, {0: 1, 1: 2, 2: 1, 3: 2});
      expect(over.seats.first.score, 4);
    });
  });

  group('when someone leaves', () {
    LudoState without(LudoState state, Set<int> gone) => LudoState(
      rules: state.rules,
      turn: state.turn,
      die: state.die,
      seats: [
        for (final one in state.seats)
          if (!gone.contains(one.seat)) one,
      ],
    );

    test('the last one left has won', () {
      final two = _engine.start(const LudoRules(), 2);
      final over = _engine.passOn(without(two, {0}));
      expect(over.turn, isNull);
      expect(over.places, {1: 1});
    });

    test('what they rolled goes with them', () {
      final rolled = _roll(_engine.start(const LudoRules(), 3), 6).$1;
      final state = _engine.passOn(without(rolled, {0}));
      expect((state.turn, state.die), (1, null));
    });

    test('a partner plays on for the pieces that are left', () {
      const rules = LudoRules(teams: true, pieces: 2);
      final state = _engine.passOn(
        without(
          _at([
            [3, 4],
            [_home, _home],
            [55, _home],
            [_home, 3],
          ], rules: rules),
          {0},
        ),
      );
      expect([for (final one in state.seats) one.score], [3, 3, 3]);
      final mine = LudoState(rules: rules, seats: state.seats, turn: 2);
      final (over, moved) = _go(mine, 1, 0);
      expect(moved.isEnd, isTrue);
      expect(over.places, {1: 2, 2: 1, 3: 2});
      expect([for (final one in over.seats) one.score], [3, 4, 3]);
    });
  });

  test('only what the rules allow is a move', () {
    final fresh = _engine.start(const LudoRules(), 2);
    for (final move in const [LudoRoll(0), LudoRoll(7), LudoPick(0)]) {
      expect(_engine.allows(fresh, move), isFalse);
      expect(() => _engine.play(fresh, move), throwsA(isA<IllegalMove>()));
    }
    final rolled = _roll(
      _at([
        [3, _yard],
        [_yard],
      ]),
      4,
    ).$1;
    expect(_engine.allows(rolled, const LudoRoll(4)), isFalse);
    expect(_engine.allows(rolled, const LudoPick(1)), isFalse);
    expect(_engine.allows(rolled, const LudoPick(0)), isTrue);
  });

  test('everyone gets to start', () {
    expect(
      [
        for (var round = 1; round <= 5; round++)
          _engine.start(const LudoRules(), 4, round: round).turn,
      ],
      [0, 1, 2, 3, 0],
    );
  });

  test('whole games are the same after every save', () {
    for (var seed = 0; seed < 40; seed++) {
      final random = Random(seed);
      final teams = seed.isEven;
      final players = teams ? 4 : 2 + seed % 3;
      final rules = LudoRules(teams: teams, pieces: seed % 4 < 2 ? 4 : 2);
      var state = _engine.start(rules, players);
      var room = ludoRoom(rules, players);
      Map<String, Object?> saved(Map<String, Object?> map) =>
          (jsonDecode(jsonEncode(map)) as Map).cast();
      while (state.turn != null) {
        final played = _engine.play(state, _engine.choose(state, random));
        final event = saved(played.event);
        expect(LudoEvent.fromMap(event).toMap(), played.event);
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
        expect(_told(state), _told(played.state));
      }
      final outcome = GameOutcome.ofRoom(room);
      expect(outcome.hasTeams, teams);
      expect(outcome.isTie, isFalse);
      expect(outcome.winners, hasLength(teams ? 2 : 1));
      expect(
        {for (final one in outcome.winners) one.seat},
        {
          for (final MapEntry(:key, :value) in state.places!.entries)
            if (value == 1) key,
        },
      );
    }
  });
}

Object _told(LudoState state) => jsonEncode([
  state.turn,
  state.die,
  state.sixes,
  state.winner,
  for (final one in state.seats)
    [one.seat, one.corner, one.score, one.pieces, one.tally.toMap()],
]);
