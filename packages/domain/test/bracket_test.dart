import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

TournamentPlayer _player(String id, {int? out, String? club}) =>
    TournamentPlayer(userId: id, name: id, outInRound: out, clubId: club);

MatchSide _side(String? id, [int? score]) =>
    MatchSide(userId: id, name: id, score: score);

TournamentMatch _match(
  int round,
  int slot,
  MatchStatus status,
  MatchSide first,
  MatchSide second, {
  String? winner,
  String? room,
}) => TournamentMatch(
  id: '$round-$slot',
  round: round,
  slot: slot,
  status: status,
  first: first,
  second: second,
  winnerId: winner,
  roomId: room,
);

TournamentDetail _cup({
  required List<TournamentPlayer> players,
  required List<TournamentMatch> matches,
  TournamentFormat format = TournamentFormat.knockout,
  TournamentStatus status = TournamentStatus.playing,
  int? rounds = 2,
  String? champion,
  ClubMatchup? clubs,
}) => TournamentDetail(
  tournament: Tournament(
    id: 't',
    name: 'Cup',
    game: GameKind.kat,
    rules: const GameRules.kat(),
    format: format,
    status: status,
    maxPlayers: 8,
    rounds: rounds,
    championId: champion,
    clubs: clubs,
  ),
  players: players,
  matches: matches,
);

void main() {
  group('the plan', () {
    test('of a knockout', () {
      const cup = TournamentFormat.knockout;
      expect(cup.planFor(2), (rounds: 1, matches: 1, byes: 0));
      expect(cup.planFor(5), (rounds: 3, matches: 4, byes: 3));
      expect(cup.planFor(8), (rounds: 3, matches: 7, byes: 0));
      expect(cup.sizes.last, 32);
    });

    test('when everyone plays everyone', () {
      expect(TournamentFormat.roundRobin.planFor(5), (
        rounds: 5,
        matches: 10,
        byes: 0,
      ));
      expect(TournamentFormat.league.planFor(4), (
        rounds: 6,
        matches: 12,
        byes: 0,
      ));
      expect(TournamentFormat.league.sizes.last, 12);
    });
  });

  group('a knockout', () {
    final ali = _side('ali', 9);
    final cup = _cup(
      players: [
        _player('ali'),
        _player('sara', out: 1),
        _player('hina'),
        _player('bilal'),
      ],
      matches: [
        _match(1, 0, MatchStatus.done, ali, _side('sara', 4), winner: 'ali'),
        _match(
          1,
          1,
          MatchStatus.playing,
          _side('hina'),
          _side('bilal'),
          room: 'r',
        ),
        _match(2, 0, MatchStatus.waiting, _side('ali'), _side(null)),
      ],
    );

    test('is in the round with a match to decide', () {
      expect(cup.liveRound, 1);
      expect(cup.stage(2).roundsLeft, 0);
    });

    test('knows who comes through to a match', () {
      final last = cup.matches.last;
      expect(cup.feederOf(last, first: true), cup.matches[0]);
      expect(cup.feederOf(last, first: false), cup.matches[1]);
      expect(cup.feederOf(cup.matches[0], first: true), isNull);
    });

    test('tells each player what is next', () {
      expect(
        cup.partOf('ali'),
        isA<MyMatchWaits>().having((p) => p.match.round, 'round', 2),
      );
      expect(
        cup.partOf('sara'),
        isA<KnockedOut>().having((p) => p.match?.id, 'match', '1-0'),
      );
      expect(cup.partOf('hina'), isA<MyMatchReady>());
      expect(cup.partOf('nobody'), isNull);
    });

    test('can be watched by the others', () {
      expect(cup.liveFor('ali').single.id, '1-1');
      expect(cup.liveFor('hina'), isEmpty);
    });

    test('ranks by how far they got', () {
      final over = _cup(
        status: TournamentStatus.finished,
        champion: 'bilal',
        players: [
          _player('ali', out: 2),
          _player('sara', out: 1),
          _player('hina', out: 1),
          _player('bilal'),
        ],
        matches: const [],
      );
      expect(
        [for (final p in over.byProgress) p.userId],
        ['bilal', 'ali', 'sara', 'hina'],
      );
      expect(over.liveRound, isNull);
      expect(over.partOf('ali'), isNull);
    });
  });

  group('everyone plays everyone', () {
    final league = _cup(
      format: TournamentFormat.roundRobin,
      rounds: 3,
      players: [_player('ali'), _player('sara'), _player('hina')],
      matches: [
        _match(1, 0, MatchStatus.done, _side('ali', 5), _side('sara', 5)),
        _match(
          2,
          0,
          MatchStatus.done,
          _side('hina', 3),
          _side('sara', 8),
          winner: 'sara',
        ),
        _match(3, 0, MatchStatus.ready, _side('ali'), _side('hina')),
      ],
    );

    test('counts points, then the difference', () {
      expect(
        [
          for (final line in league.table)
            (line.player.userId, line.points, line.difference, line.played),
        ],
        [('sara', 4, 5, 2), ('ali', 1, 0, 1), ('hina', 0, -5, 1)],
      );
    });

    test('a player who is done waits for the others', () {
      expect(league.partOf('sara'), isA<MyMatchesPlayed>());
      expect(
        league.partOf('ali'),
        isA<MyMatchReady>().having((p) => p.left, 'left', 1),
      );
    });
  });

  test('a club match adds up for the clubs', () {
    final match = _cup(
      format: TournamentFormat.clubs,
      clubs: const ClubMatchup(
        clubAId: 'a',
        clubBId: 'b',
        clubAName: 'A',
        clubBName: 'B',
      ),
      players: [
        _player('ali', club: 'a'),
        _player('sara', club: 'b'),
      ],
      matches: [
        _match(
          1,
          0,
          MatchStatus.done,
          _side('ali', 2),
          _side('sara', 3),
          winner: 'sara',
        ),
        _match(2, 0, MatchStatus.done, _side('ali', 2), _side('sara', 2)),
      ],
    );
    expect(match.clubPoints, (1, 4));
  });
}
