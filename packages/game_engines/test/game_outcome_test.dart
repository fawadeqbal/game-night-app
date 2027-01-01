import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

/// The cases of the web's `tests/outcome.mjs`, and every size of every game.
void main() {
  OutcomePlayer p(
    String id,
    int seat,
    int score,
    int place, {
    bool hasLeft = false,
  }) => OutcomePlayer(
    userId: id,
    name: id.toUpperCase(),
    seat: seat,
    score: score,
    place: place,
    hasLeft: hasLeft,
  );
  String ids(Iterable<OutcomePlayer> players) =>
      players.map((player) => player.userId).join();

  group('doubles', () {
    // Partners are a and c, in seats 0 and 2.
    final doubles = [
      p('a', 0, 12, 1),
      p('c', 2, 12, 1),
      p('b', 1, 5, 3),
      p('d', 3, 5, 3),
    ];
    GameOutcome of(List<OutcomePlayer> players, String me) =>
        GameOutcome.of(GameKind.carrom, players, userId: me);

    test('partners win together, and that is no tie', () {
      for (final me in ['a', 'c']) {
        final outcome = of(doubles, me);
        expect(outcome.result, OutcomeFor.win);
        expect(outcome.isTie, isFalse);
        expect(ids(outcome.winners), 'ac');
      }
    });

    test('the other team is second, not third', () {
      final outcome = of(doubles, 'd');
      expect(outcome.result, OutcomeFor.loss);
      expect(outcome.mine!.place, 2);
      expect(ids(outcome.mine!.players), 'bd');
    });

    test('someone watching sees both winners', () {
      final outcome = of(doubles, 'zz');
      expect(outcome.result, OutcomeFor.watched);
      expect(outcome.mine, isNull);
      expect(ids(outcome.winners), 'ac');
    });

    test('two level teams tie', () {
      final outcome = of([
        for (final x in doubles) p(x.userId, x.seat, 7, 1),
      ], 'a');
      expect(outcome.result, OutcomeFor.tie);
      expect(outcome.winningSides, hasLength(2));
    });

    test('seats with gaps still pair up in seat order', () {
      final outcome = of([
        p('a', 0, 12, 1),
        p('d', 5, 12, 1),
        p('b', 2, 3, 3),
        p('c', 6, 3, 3),
      ], 'a');
      expect(ids(outcome.winners), 'ad');
    });

    test('a player whose partner left still wins', () {
      final players = [
        p('a', 0, 12, 1),
        p('b', 1, 5, 2),
        p('d', 3, 5, 2),
        p('c', 2, 12, 4, hasLeft: true),
      ];
      expect(of(players, 'a').result, OutcomeFor.win);
      expect(of(players, 'c').result, OutcomeFor.left);
      expect(of(players, 'a').isWalkover, isFalse);
    });

    test('a team that leaves loses, whatever it had', () {
      final outcome = of([
        p('b', 1, 2, 1),
        p('d', 3, 2, 1),
        p('a', 0, 9, 3, hasLeft: true),
        p('c', 2, 9, 3, hasLeft: true),
      ], 'b');
      expect(outcome.result, OutcomeFor.win);
      expect(outcome.isWalkover, isTrue);
    });

    test('is still a win with one loser missing from the list', () {
      expect(of(doubles.sublist(0, 3), 'a').result, OutcomeFor.win);
    });
  });

  test('in Rung partners win together', () {
    final outcome = GameOutcome.of(GameKind.rung, [
      p('b', 1, 7, 1),
      p('d', 3, 7, 1),
      p('a', 0, 4, 3),
      p('c', 2, 4, 3),
    ], userId: 'd');
    expect(outcome.result, OutcomeFor.win);
    expect(outcome.isTie, isFalse);
    expect(ids(outcome.winners), 'bd');
  });

  for (final game in GameKind.values) {
    group('${game.id}, everyone for themselves', () {
      GameOutcome of(List<OutcomePlayer> players, String me) =>
          GameOutcome.of(game, players, userId: me);

      test('two', () {
        final duel = [p('a', 0, 9, 1), p('b', 1, 4, 2)];
        expect(of(duel, 'a').result, OutcomeFor.win);
        expect(of(duel, 'b').result, OutcomeFor.loss);
        expect(of(duel, 'a').hasTeams, isFalse);
        final draw = [p('a', 0, 9, 1), p('b', 1, 9, 1)];
        expect(of(draw, 'b').result, OutcomeFor.tie);
      });

      test('the other one left', () {
        final outcome = of([
          p('a', 0, 1, 1),
          p('b', 1, 4, 2, hasLeft: true),
        ], 'a');
        expect(outcome.result, OutcomeFor.win);
        expect(outcome.isWalkover, isTrue);
        expect(outcome.sidesLeft, 1);
      });

      if (game case GameKind.carrom || GameKind.rung) return;

      test('three', () {
        final shared = [p('a', 0, 9, 1), p('b', 1, 9, 1), p('c', 2, 4, 3)];
        expect(of(shared, 'a').result, OutcomeFor.tie);
        expect(ids(of(shared, 'c').winners), 'ab');
        expect(of(shared, 'c').mine!.place, 3);
        final second = [p('c', 2, 4, 2), p('a', 0, 9, 1), p('b', 1, 4, 2)];
        expect(of(second, 'b').result, OutcomeFor.loss);
        expect(of(second, 'b').isTie, isFalse);
        expect(ids(of(second, 'b').players), 'acb');
      });

      test('four', () {
        final four = [
          p('a', 0, 9, 1),
          p('b', 1, 8, 2),
          p('c', 2, 4, 3),
          p('d', 3, 1, 4),
        ];
        final outcome = of(four, 'c');
        expect(outcome.result, OutcomeFor.loss);
        expect(outcome.hasTeams, isFalse);
        expect(outcome.sides.map((side) => side.place), [1, 2, 3, 4]);
      });
    });
  }

  group('from a room', () {
    RoomPlayer player(
      String id,
      int seat,
      int score, {
      int? place,
      bool forfeited = false,
    }) => RoomPlayer(
      userId: id,
      name: id,
      seat: seat,
      score: score,
      forfeited: forfeited,
      state: {'place': ?place},
    );
    RoomSnapshot room(GameRules rules, List<RoomPlayer> players) =>
        RoomSnapshot(
          room: Room(
            id: 'r',
            code: 'ABC234',
            game: rules.game,
            name: 'Friday',
            hostId: 'a',
            rules: rules,
            status: RoomStatus.finished,
            kind: RoomKind.casual,
            round: 1,
            maxPlayers: 8,
            updatedAt: DateTime(2026, 12, 22),
          ),
          players: players,
        );

    test('the higher score is above, and who left is last', () {
      final outcome = GameOutcome.ofRoom(
        room(const GameRules.doubleSix(), [
          player('a', 0, 20),
          player('b', 1, 90, forfeited: true),
          player('c', 2, 31),
          player('d', 3, 20),
        ]),
        userId: 'b',
      );
      expect(ids(outcome.players), 'cadb');
      expect(outcome.sides.map((side) => side.place), [1, 2, 2, 4]);
      expect(outcome.result, OutcomeFor.left);
      expect(ids(outcome.winners), 'c');
    });

    test('in Snakes who finished first is first', () {
      final outcome = GameOutcome.ofRoom(
        room(const GameRules.snakes(), [
          player('a', 0, 97),
          player('b', 1, 100, place: 2),
          player('c', 2, 100, place: 1),
          player('d', 3, 12),
        ]),
        userId: 'c',
      );
      expect(ids(outcome.players), 'cbad');
      expect(outcome.result, OutcomeFor.win);
      expect(outcome.isTie, isFalse);
    });

    test('someone who left the room since is still in it', () {
      final outcome = GameOutcome.ofRoom(
        room(const GameRules.doubleSix(), [player('a', 0, 20)]),
        userId: 'a',
        gone: [player('b', 1, 31)],
      );
      expect(outcome.result, OutcomeFor.loss);
      expect(outcome.isWalkover, isFalse);
    });
  });

  test('from history', () {
    final outcome = GameOutcome.ofRecord(
      GameRecord(
        id: 'g',
        game: GameKind.carrom,
        roomName: 'Friday',
        round: 1,
        rules: const GameRules.carrom(players: 4),
        finishedAt: DateTime(2026, 12, 22),
        players: const [
          GameRecordPlayer(userId: 'a', name: 'A', seat: 0, score: 9, rank: 1),
          GameRecordPlayer(userId: 'c', name: 'C', seat: 2, score: 9, rank: 1),
          GameRecordPlayer(userId: 'b', name: 'B', seat: 1, score: 2, rank: 3),
          GameRecordPlayer(userId: 'd', name: 'D', seat: 3, score: 2, rank: 3),
        ],
      ),
      userId: 'c',
    );
    expect(outcome.iWon, isTrue);
    expect(outcome.isTie, isFalse);
  });
}
