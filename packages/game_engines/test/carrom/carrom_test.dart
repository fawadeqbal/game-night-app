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
  bool isBackHit = false,
}) => (
  pocketed: pocketed,
  isStrikerIn: isStrikerIn,
  hasTouched: hasTouched,
  isBackHit: isBackHit,
);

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

void main() {
  test('partners sit opposite and turns go to the right', () {
    final game = _game(players: 4);
    expect(game.sides, {0: 0, 1: 3, 2: 2, 3: 1});
    expect(game.teams, {0: 0, 1: 1, 2: 0, 3: 1});
    expect(_game().sides, {0: 0, 1: 2});
    expect(CarromRulebook.nextSeat([0, 1, 3], 1), 3);
    expect(CarromRulebook.nextSeat([0, 1, 3], 3), 0);
  });

  test('the break has three tries to touch a piece', () {
    var game = CarromGame.start([0, 1], target: 0);
    for (final next in [0, 0, 1]) {
      final judged = _stroke(game, 0, _facts([], hasTouched: false));
      expect(judged.verdict.isNoBreak, isTrue);
      expect(judged.verdict.next, next);
      game = judged.game;
    }
    expect(game.hasBroken, isTrue);
  });

  group('the queen', () {
    test('goes back before any piece of their own', () {
      final judged = _stroke(_game(), 0, _facts([0]));
      expect(judged.verdict.queen, CarromQueen.early);
      expect(judged.left, contains(0));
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
    test('brings back what went in and one piece more', () {
      final judged = _stroke(
        _game(gone: [_white[0]]),
        0,
        _facts([_white[1]], isStrikerIn: true),
      );
      expect(judged.verdict.foul, CarromFoul.striker);
      expect(judged.verdict.penalty, _white[0]);
      expect(judged.left, containsAll([_white[0], _white[1]]));
      expect(judged.verdict.next, 1);
    });

    test('is owed when there is nothing to give back', () {
      final owed = _stroke(_game(), 0, _facts([], isBackHit: true));
      expect(owed.verdict.foul, CarromFoul.back);
      expect(owed.verdict.hasDue, isTrue);
      expect(owed.game.dues, (1, 0));
      final paid = _stroke(owed.game, 0, _facts([_white[2]]));
      expect(paid.verdict.paid, [_white[2]]);
      expect(paid.game.dues, (0, 0));
      expect(paid.verdict.shootsAgain, isTrue);
    });
  });

  group('the last piece', () {
    test('stays out until the queen is covered', () {
      final judged = _stroke(
        _game(gone: _white.sublist(1)),
        0,
        _facts([_white.first]),
      );
      expect(judged.verdict.illegal, CarromIllegal.last);
      expect(judged.left, contains(_white.first));
      expect(judged.verdict.penalty, _white[1]);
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

  group('a shot', () {
    final state = _engine.start(const GameRules.carrom(), 2);
    bool allows(double x, double y, double vx, double vy) => _engine.allows(
      state,
      _engine.strokeOf(state, CarromShot(x: x, y: y, vx: vx, vy: vy)),
    );

    test('starts on their baseline and goes up the board', () {
      expect(allows(500, 860, 0, -900), isTrue);
      expect(allows(500, 800, 0, -900), isFalse);
      expect(allows(150, 860, 0, -900), isFalse);
      expect(allows(500, 860, 900, 0), isFalse);
      expect(allows(500, 860, 0, 900), isFalse);
      expect(allows(500, 860, 0, -2700), isFalse);
      expect(allows(500, 140, 0, 900), isFalse);
    });

    test('never starts on a piece', () {
      final crowded = CarromState(
        rules: state.rules,
        game: state.game,
        pieces: const [(id: 1, x: 510, y: 850)],
        seats: state.seats,
        turn: 0,
      );
      final stroke = CarromStroke(
        shot: const CarromShot(x: 500, y: 860, vx: 0, vy: -900),
        facts: _facts([]),
        board: crowded.pieces,
      );
      expect(_engine.allows(crowded, stroke), isFalse);
    });

    test('is refused when the board does not fit the rules', () {
      final stroke = CarromStroke(
        shot: const CarromShot(x: 500, y: 860, vx: 0, vy: -900),
        facts: _facts([_white.first]),
        board: CarromBoard.rack,
      );
      expect(() => _engine.play(state, stroke), throwsA(isA<IllegalMove>()));
    });

    test('films every place it was in', () {
      final run = CarromPhysics.run(
        CarromBoard.rack,
        const CarromShot(x: 500, y: 860, vx: 0, vy: -2400),
        hasFrames: true,
      );
      expect(run.frames.length, greaterThan(60));
      expect(run.frames.first.length, 2 * 20);
      expect(
        run.time.inMilliseconds,
        closeTo(run.frames.length * 1000 / CarromRun.framesPerSecond, 40),
      );
      expect(run.moments.whereType<CarromKnock>(), isNotEmpty);
    });
  });

  test('the striker covers a red circle or stays clear of it', () {
    expect(CarromBoard.spotOn(0, 0), (200, 860));
    expect(CarromBoard.spotOn(.04, 0), (200, 860));
    expect(CarromBoard.spotOn(.06, 0), (263, 860));
    expect(CarromBoard.spotOn(1, 2), (200, 140));
    for (var side = 0; side < 4; side++) {
      final (x, y) = CarromBoard.spotOn(.3, side);
      expect(CarromBoard.seenFrom(x, y, side), (380, 860));
    }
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
