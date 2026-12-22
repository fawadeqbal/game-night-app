import 'dart:convert';
import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

const _engine = KatEngine();
const _nine = KatRules();

/// [board] with every piece placed, and [side] to move.
KatState _at(
  Map<int, KatSide> board, {
  KatRules rules = _nine,
  KatSide side = KatSide.light,
  (int, int) hands = (0, 0),
  int quiet = 0,
}) {
  int bits(KatSide side) => [
    for (final MapEntry(:key, :value) in board.entries)
      if (value == side) 1 << key,
  ].fold(0, (all, bit) => all | bit);
  return KatState(
    rules: rules,
    lightSeat: 0,
    position: KatPosition(
      pieces: (bits(KatSide.light), bits(KatSide.dark)),
      hands: hands,
      side: side,
      quiet: quiet,
      made: 20,
    ),
    seats: const [KatSeat(seat: 0), KatSeat(seat: 1)],
  );
}

Map<int, KatSide> _board({
  List<int> light = const [],
  List<int> dark = const [],
}) => {
  for (final at in light) at: KatSide.light,
  for (final at in dark) at: KatSide.dark,
};

KatEvent _play(KatState state, KatMove move) =>
    KatEvent.fromMap(_engine.play(state, move).event);

RoomSnapshot _room() => RoomSnapshot(
  room: Room(
    id: 'r',
    code: 'ABC234',
    game: GameKind.kat,
    name: 'Kat',
    hostId: 'a',
    rules: _nine,
    status: RoomStatus.playing,
    kind: RoomKind.casual,
    round: 1,
    maxPlayers: 2,
    turnSeat: 0,
    updatedAt: DateTime.utc(2026),
  ),
  players: [
    for (final (seat, id) in ['a', 'b'].indexed)
      RoomPlayer(userId: id, name: id, seat: seat),
  ],
);

void main() {
  test('points are named as players write them down', () {
    final nine = KatBoard.of(9);
    expect([0, 2, 4, 9, 23].map(nine.nameOf), ['a7', 'g7', 'g1', 'd6', 'c4']);
    expect(KatBoard.of(3).nameOf(KatBoard.middle), 'b2');
  });

  group('a row of three', () {
    final open = _at(
      _board(light: [0, 1, 9, 20], dark: [4, 5, 12, 23]),
      hands: (1, 0),
    );

    test('has to take a piece', () {
      expect(_engine.allows(open, const KatMove(2)), isFalse);
      expect(_engine.allows(open, const KatMove(2, takes: [9])), isFalse);
      expect(_engine.allows(open, const KatMove(2, takes: [4, 5])), isFalse);
      final event = _play(open, const KatMove(2, takes: [4]));
      expect(event.turn!.mills, 1);
      expect(event.position.at(4), isNull);
      expect(event.position.quiet, 0);
    });

    test('spares the rows of the other player, unless it has nothing else', () {
      final rows = _board(light: [0, 1], dark: [12, 13, 14, 23]);
      final guarded = _at(rows, hands: (3, 0));
      expect(_engine.allows(guarded, const KatMove(2, takes: [13])), isFalse);
      expect(_engine.allows(guarded, const KatMove(2, takes: [23])), isTrue);

      final always = _at(
        rows,
        hands: (3, 0),
        rules: const KatRules(take: KatTake.always),
      );
      expect(_engine.allows(always, const KatMove(2, takes: [13])), isTrue);

      final only = _board(light: [0, 1], dark: [12, 13, 14]);
      expect(
        _engine.allows(_at(only, hands: (3, 1)), const KatMove(2, takes: [13])),
        isTrue,
      );
      final strict = _at(
        only,
        hands: (3, 1),
        rules: const KatRules(take: KatTake.strict),
      );
      expect(_engine.allows(strict, const KatMove(2, takes: [13])), isFalse);
      expect(_engine.allows(strict, const KatMove(2)), isTrue);
    });

    test('and another at once takes two by that rule', () {
      final board = _board(light: [0, 1, 3, 4], dark: [9, 11, 13, 15, 17]);
      const move = KatMove(2, takes: [9, 13]);
      expect(_engine.allows(_at(board, hands: (1, 0)), move), isFalse);
      final double = _at(
        board,
        hands: (1, 0),
        rules: const KatRules(doubleTake: true),
      );
      expect(_play(double, move).turn!.mills, 2);
    });
  });

  group('moving', () {
    test('goes along a line, or anywhere with three pieces left', () {
      final board = _board(light: [0, 3, 20], dark: [5, 7, 12, 23]);
      expect(_engine.allows(_at(board), const KatMove(9, from: 0)), isTrue);
      expect(_play(_at(board), const KatMove(9, from: 0)).turn!.hasFlown, true);
      final walks = _at(board, rules: const KatRules(fly: false));
      expect(_engine.allows(walks, const KatMove(9, from: 0)), isFalse);
      expect(_engine.allows(walks, const KatMove(1, from: 0)), isTrue);
      expect(_engine.allows(walks, const KatMove(4, from: 5)), isFalse);
    });

    test('waits until every piece is placed', () {
      final state = _at(
        _board(light: [0], dark: [5]),
        hands: (1, 1),
      );
      expect(_engine.allows(state, const KatMove(1, from: 0)), isFalse);
      expect(_engine.allows(state, const KatMove(0)), isFalse);
      expect(_engine.allows(state, const KatMove(1)), isTrue);
    });
  });

  group('the game ends', () {
    test('with two pieces left', () {
      final state = _at(_board(light: [0, 1, 3, 20], dark: [12, 5, 23]));
      final played = _engine.play(state, const KatMove(2, from: 3, takes: [5]));
      final event = KatEvent.fromMap(played.event);
      expect(event.end, KatEnd.two);
      expect(event.winner, KatSide.light);
      expect(played.state.places, {0: 1, 1: 2});
      expect(played.state.seats.map((seat) => seat.score), [2, 0]);
      expect(
        () => _engine.play(played.state, const KatMove(3)),
        throwsA(isA<IllegalMove>()),
      );
    });

    test('when the other player has no move', () {
      final state = _at(
        _board(light: [9, 6, 15, 22], dark: [0, 1, 7, 8]),
        rules: const KatRules(fly: false),
      );
      expect(_play(state, const KatMove(23, from: 22)).end, isNull);
      final shut = _at(
        _board(light: [3, 9, 6, 15], dark: [0, 1, 7, 8]),
        rules: const KatRules(fly: false),
      );
      final event = _play(shut, const KatMove(2, from: 3));
      expect(event.end, KatEnd.block);
      expect(event.winner, KatSide.light);
    });

    test('in a draw after too many quiet moves', () {
      final state = _at(
        _board(light: [0, 3, 20, 9], dark: [5, 12, 23, 14]),
        quiet: 49,
      );
      final played = _engine.play(state, const KatMove(1, from: 0));
      expect(played.event['end'], 'quiet');
      expect(played.state.places, {0: 1, 1: 1});
      expect(played.state.seats.map((seat) => seat.score), [1, 1]);
    });

    test('in a draw when a position comes back twice', () {
      var state = _at(_board(light: [0, 3, 20, 9], dark: [5, 12, 23, 14]));
      const round = [
        KatMove(1, from: 0),
        KatMove(4, from: 5),
        KatMove(0, from: 1),
        KatMove(5, from: 4),
      ];
      Map<String, Object?>? last;
      var moves = 0;
      while (state.turn != null) {
        // What was saved has to be enough to count on.
        state = _engine.read(_engine.write(state, _room()));
        final played = _engine.play(state, round[moves++ % 4]);
        (state, last) = (played.state, played.event);
      }
      expect(last!['end'], 'rep');
      expect(moves, 9);
    });
  });

  test('players can end it themselves', () {
    final state = _engine.start(_nine, 2);
    final given = _engine.conclude(state, gaveUp: 0);
    expect(given.state.places, {0: 2, 1: 1});
    expect(KatEvent.fromMap(given.event).winner, KatSide.dark);
    final agreed = _engine.conclude(state);
    expect(agreed.state.seats.map((seat) => seat.score), [1, 1]);
    expect(_engine.readMove(agreed.event), isNull);
  });

  group('the saved form', () {
    test('of a board the server sent is read from the newest move', () {
      final room = _room();
      expect(_engine.read(room).position.hands, (9, 9));
      expect(_engine.read(room).turn, 0);

      final played = _engine.play(_engine.start(_nine, 2), const KatMove(4));
      final next = room.copyWith(
        room: room.room.copyWith(turnSeat: 1, state: {'w': 0}),
        lastMove: RoomEvent(
          id: 1,
          round: 1,
          kind: 'roll',
          data: (jsonDecode(jsonEncode(played.event)) as Map).cast(),
          at: DateTime.utc(2026),
        ),
      );
      final state = _engine.read(next);
      expect(state.position.at(4), KatSide.light);
      expect(state.position.hands, (8, 9));
      expect(state.turn, 1);
    });

    test('of an agreed draw has a board and no move', () {
      final event = KatEvent.fromMap({
        'b': '0' * 24,
        'h': [3, 3],
        't': 1,
        'w': 1,
        'end': 'agree',
        'win': 0,
        'mv': null,
      });
      expect(event.end, KatEnd.agree);
      expect(event.turn, isNull);
      expect(_engine.readMove(event.toMap(24)), isNull);
    });
  });

  group('the computer', () {
    test('takes a row when it can', () {
      final state = _at(
        _board(light: [0, 1, 11, 20], dark: [5, 12, 14, 18, 23]),
        hands: (1, 0),
      );
      for (final level in [BotLevel.medium, BotLevel.hard]) {
        expect(_engine.choose(state, Random(1), level: level).to, 2);
      }
    });

    for (final pieces in [3, 6, 9, 12]) {
      test('plays whole games with $pieces pieces by the rules', () {
        final random = Random(pieces);
        var state = _engine.start(KatRules(pieces: pieces), 2);
        for (var moves = 0; state.turn != null; moves++) {
          expect(moves, lessThan(400));
          final level = state.turn == 0 ? BotLevel.medium : BotLevel.easy;
          state = _engine
              .play(state, _engine.choose(state, random, level: level))
              .state;
        }
        expect(state.places, isNotNull);
      });
    }

    test('is stronger on hard than on easy', () {
      final random = Random(4);
      var wins = 0;
      for (var game = 0; game < 4; game++) {
        var state = _engine.start(const KatRules(pieces: 6), 2);
        while (state.turn != null) {
          final level = state.turn == game % 2 ? BotLevel.hard : BotLevel.easy;
          state = _engine
              .play(state, _engine.choose(state, random, level: level))
              .state;
        }
        if (state.places![game % 2] == 1) wins++;
      }
      expect(wins, greaterThanOrEqualTo(3));
    });
  });
}
