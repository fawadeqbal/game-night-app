import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

const _engine = CarromEngine();
final _white = CarromColor.white.pieces;
final _black = CarromColor.black.pieces;

CarromFacts _facts(
  List<int> pocketed, {
  bool isStrikerIn = false,
  bool hasTouched = true,
}) => (pocketed: pocketed, isStrikerIn: isStrikerIn, hasTouched: hasTouched);

CarromGame _game({
  int players = 2,
  int target = 0,
  List<int> gone = const [],
  (int, int) dues = const (0, 0),
  (int, int) points = const (0, 0),
  int queenOf = CarromGame.none,
  int number = 1,
}) =>
    CarromGame.start([
      for (var seat = 0; seat < players; seat++) seat,
    ], target: target).copyWith(
      hasBroken: true,
      pieces: [
        for (final id in CarromGame.allPieces)
          if (!gone.contains(id)) id,
      ],
      dues: dues,
      points: points,
      queenOf: queenOf,
      number: number,
    );

CarromJudged _stroke(CarromGame game, int seat, CarromFacts facts) =>
    CarromRulebook.stroke(game, seat, facts, game.teams.keys);

RoomSnapshot _room(GameRules rules, int players) => RoomSnapshot(
  room: Room(
    id: 'r',
    code: 'ABCD',
    game: GameKind.carrom,
    name: '',
    hostId: 'p0',
    rules: rules,
    status: RoomStatus.playing,
    kind: RoomKind.casual,
    round: 1,
    maxPlayers: players,
    turnSeat: 0,
    updatedAt: DateTime.utc(2026),
  ),
  players: [
    for (var seat = 0; seat < players; seat++)
      RoomPlayer(userId: 'p$seat', name: 'p$seat', seat: seat),
  ],
);

double _fromMiddle(CarromPiece piece) {
  final (x, y) = (piece.x - CarromBoard.middle, piece.y - CarromBoard.middle);
  return sqrt(x * x + y * y);
}

void main() {
  test('partners sit opposite and turns go to the right', () {
    final game = _game(players: 4);
    expect(game.sides, {0: 0, 1: 3, 2: 2, 3: 1});
    expect(game.teams, {0: 0, 1: 1, 2: 0, 3: 1});
    expect(_game().sides, {0: 0, 1: 2});
    expect(CarromRulebook.nextSeat([0, 1, 3], 1), 3);
    expect(CarromRulebook.nextSeat([0, 1, 3], 3), 0);
  });

  test('they take turns at the break, and the breaker has white', () {
    for (final (players, round, breaker) in [
      (2, 1, 0),
      (2, 2, 1),
      (2, 3, 0),
      (4, 3, 2),
      (4, 4, 3),
    ]) {
      final state = _engine.start(
        GameRules.carrom(players: players),
        players,
        round: round,
      );
      expect(state.turn, breaker);
      expect(state.game.breaker, breaker);
      expect(state.game.whiteTeam, breaker % 2);
    }
  });

  test('the outer ring is white and black in turn', () {
    final ring =
        [
          for (final piece in CarromBoard.rack)
            if (_fromMiddle(piece) > 80) piece,
        ]..sort(
          (a, b) => atan2(a.y - CarromBoard.middle, a.x - CarromBoard.middle)
              .compareTo(
                atan2(b.y - CarromBoard.middle, b.x - CarromBoard.middle),
              ),
        );
    expect(ring, hasLength(12));
    for (final (at, piece) in ring.indexed) {
      expect(
        CarromColor.of(piece.id),
        isNot(CarromColor.of(ring[(at + 1) % 12].id)),
      );
    }
  });

  test('the break has three tries to touch a piece', () {
    var game = CarromGame.start([0, 1], target: 0);
    for (final next in [0, 0, 1]) {
      final judged = _stroke(game, 0, _facts([], hasTouched: false));
      expect(judged.verdict.isNoBreak, isTrue);
      expect(judged.verdict.next, next);
      game = judged.game;
    }
    // The next player gets three of their own.
    expect(game.hasBroken, isFalse);
    expect(game.breakTries, 0);
  });

  group('the queen', () {
    test('goes back before any piece of their own', () {
      final judged = _stroke(_game(), 0, _facts([0]));
      expect(judged.verdict.queen, CarromQueen.early);
      expect(judged.left, contains(0));
      expect(judged.verdict.next, 1);
    });

    test('may go in with a piece of their own', () {
      final both = _stroke(_game(gone: [_white[0]]), 0, _facts([0, _white[1]]));
      expect(both.verdict.queen, CarromQueen.cover);
      expect(both.game.queenOf, 0);
      // As the first piece of the board she still has to be covered.
      final first = _stroke(_game(), 0, _facts([0, _white[1]]));
      expect(first.verdict.queen, CarromQueen.pend);
      expect(first.verdict.next, 0);
      final two = _stroke(_game(), 0, _facts([0, _white[1], _white[2]]));
      expect(two.verdict.queen, CarromQueen.cover);
    });

    test('goes back while a piece is owed', () {
      final judged = _stroke(
        _game(gone: [_white[0]], dues: (1, 0)),
        0,
        _facts([0, _white[1]]),
      );
      expect(judged.verdict.queen, CarromQueen.early);
      expect(judged.verdict.paid, [_white[1]]);
      expect(judged.game.dues, (0, 0));
      expect(judged.verdict.next, 1);
    });

    test('waits for her cover for one stroke', () {
      final taken = _stroke(_game(gone: [_white[0]]), 0, _facts([0]));
      expect(taken.verdict.queen, CarromQueen.pend);
      expect(taken.verdict.next, 0);

      final covered = _stroke(taken.game, 0, _facts([_white[1]]));
      expect(covered.verdict.queen, CarromQueen.cover);
      expect(covered.game.queenOf, 0);

      final missed = _stroke(taken.game, 0, _facts([]));
      expect(missed.verdict.queen, CarromQueen.back);
      expect(missed.left, contains(0));

      final passed = CarromRulebook.pass(taken.game, 0, [0, 1]);
      expect(passed.verdict.queen, CarromQueen.back);
      expect(passed.verdict.next, 1);
    });
  });

  group('a foul', () {
    test('ends the turn and brings one piece back', () {
      final judged = _stroke(
        _game(gone: [_white[0]]),
        0,
        _facts([], isStrikerIn: true),
      );
      expect(judged.verdict.foul, CarromFoul.striker);
      expect(judged.verdict.penalty, _white[0]);
      expect(judged.left, contains(_white[0]));
      expect(judged.verdict.next, 1);
    });

    test('with a piece of their own is another stroke', () {
      final judged = _stroke(
        _game(gone: [_white[0]]),
        0,
        _facts([_white[1]], isStrikerIn: true),
      );
      expect(judged.verdict.penalty, _white[0]);
      expect(judged.left, containsAll([_white[0], _white[1]]));
      expect(judged.verdict.shootsAgain, isTrue);
      expect(judged.verdict.next, 0);
    });

    test('leaves their pieces where they went', () {
      final judged = _stroke(
        _game(gone: [_white[0]]),
        0,
        _facts([_black[0]], isStrikerIn: true),
      );
      expect(judged.left, isNot(contains(_black[0])));
      expect(judged.verdict.next, 1);
    });

    test('is owed when there is nothing to give back', () {
      final owed = _stroke(_game(), 0, _facts([], isStrikerIn: true));
      expect(owed.verdict.hasDue, isTrue);
      expect(owed.game.dues, (1, 0));
      final paid = _stroke(owed.game, 0, _facts([_white[2]]));
      expect(paid.verdict.paid, [_white[2]]);
      expect(paid.game.dues, (0, 0));
      expect(paid.verdict.shootsAgain, isTrue);
    });
  });

  group('the last piece', () {
    test('covers the queen and wins the board', () {
      final game = _game(gone: _white.sublist(1));
      final taken = _stroke(game, 0, _facts([0]));
      expect(taken.verdict.queen, CarromQueen.pend);
      for (final (from, pocketed) in [
        (taken.game, [_white.first]),
        (game, [0, _white.first]),
      ]) {
        final won = _stroke(from, 0, _facts(pocketed));
        expect(won.verdict.queen, CarromQueen.cover);
        expect(won.verdict.illegal, isNull);
        expect(won.verdict.winner, 0);
        expect(won.verdict.points, 9 + 3);
      }
    });

    test('before the queen loses the board', () {
      final lost = _stroke(
        _game(gone: _white.sublist(1)),
        0,
        _facts([_white.first]),
      );
      expect(lost.verdict.illegal, CarromIllegal.last);
      expect(lost.verdict.winner, 1);
      expect(lost.verdict.points, 3);
      expect(lost.verdict.isOver, isTrue);
    });

    test('of the other side loses the board', () {
      final lost = _stroke(
        _game(gone: [0, ..._black.sublist(1), ..._white.take(3)], queenOf: 0),
        0,
        _facts([_black.first]),
      );
      expect(lost.verdict.illegal, CarromIllegal.opp);
      expect(lost.verdict.winner, 1);
      // The queen was covered by the side that lost.
      expect(lost.verdict.points, 6);
    });

    test('comes back with the striker', () {
      final judged = _stroke(
        _game(gone: [0, ..._white.sublist(1)], queenOf: 0),
        0,
        _facts([_white.first], isStrikerIn: true),
      );
      expect(judged.verdict.winner, isNull);
      expect(judged.left, containsAll([_white.first, _white[1]]));
      expect(judged.verdict.next, 0);
    });

    test('wins the board, with the queen for those who have her', () {
      final gone = [0, ..._white.sublist(1), ..._black.take(4)];
      final won = _stroke(
        _game(gone: gone, queenOf: 0),
        0,
        _facts([_white.first]),
      );
      expect(won.verdict.winner, 0);
      expect(won.verdict.points, 5 + 3);
      expect(won.verdict.isOver, isTrue);
      final other = _stroke(
        _game(gone: gone, queenOf: 1),
        0,
        _facts([_white.first]),
      );
      expect(other.verdict.points, 5);
    });

    test('starts a new board while nobody has the points', () {
      final won = _stroke(
        _game(gone: [0, ..._white.sublist(1)], queenOf: 0, target: 25),
        0,
        _facts([_white.first]),
      );
      expect(won.game.points, (12, 0));
      expect(won.verdict.isNewBoard, isTrue);
      expect(won.verdict.next, 1);
      expect(won.game.whiteTeam, 1);
      expect(won.game.pieces, CarromGame.allPieces);
    });

    test('adds nothing for the queen from 22 points on', () {
      final won = _stroke(
        _game(
          gone: [0, ..._white.sublist(1), ..._black.sublist(1)],
          queenOf: 0,
          target: 25,
          points: (22, 3),
        ),
        0,
        _facts([_white.first]),
      );
      expect(won.verdict.points, 1);
      expect(won.verdict.isOver, isFalse);
    });
  });

  for (final (players, target) in [(2, 0), (4, 0), (2, 12)]) {
    test('$players computers finish a game to $target', () {
      final random = Random(players + target);
      final rules = GameRules.carrom(players: players, target: target);
      var state = _engine.start(rules, players);
      var room = _engine.write(state, _room(rules, players));
      RoomEvent? last;
      for (var turns = 0; state.turn != null; turns++) {
        expect(turns, lessThan(400));
        final played = _engine.play(
          state,
          turns % 9 == 8
              ? _engine.passOf(state)
              : _engine.choose(state, random, level: BotLevel.hard),
        );
        // A game that is put away and taken out again is the same game.
        last = RoomEvent(
          id: turns + 1,
          kind: 'roll',
          round: 1,
          at: DateTime.utc(2026),
          data: played.event,
        );
        room = _engine.write(played.state, room).copyWith(lastMove: last);
        state = _engine.read(room);
        expect(_engine.write(state, room), room);
        final event = CarromEvent.tryParse(played.event, state.game)!;
        expect(event.toMap(), played.event);
      }
      expect(
        state.places!.values.where((place) => place == 1),
        hasLength(players ~/ 2),
      );
      final outcome = GameOutcome.ofRoom(room);
      expect(outcome.sides, hasLength(2));
      expect(outcome.isTie, isFalse);

      // The server empties the room; the last stroke still tells the score.
      final emptied = _engine.read(
        room.copyWith(room: room.room.copyWith(state: const {})),
      );
      expect(emptied.game.points, state.game.points);
      expect(emptied.game.won, state.game.won);
      expect(emptied.pieces, hasLength(state.pieces.length));
    });
  }
}
