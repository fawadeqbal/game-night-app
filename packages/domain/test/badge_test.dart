import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

void main() {
  final player = PlayerProfile(
    userId: 'me',
    name: 'Me',
    since: DateTime(2026),
    relation: Relation.me,
    gamesTogether: 0,
    all: const PlayRecord(games: 90, wins: 60),
    withOthers: const PlayRecord(games: 24, wins: 10),
    byGame: const {
      GameKind.snakes: GameStats(
        record: PlayRecord(games: 3, wins: 1),
        best: 100,
        average: 80,
        points: 240,
      ),
    },
    dice: const DiceRecords(bestResult: 30, longestChain: 2, chains: 9),
    winStreak: 3,
    winStreakGames: const ['g2'],
    recent: const [],
    tournaments: const TournamentRecord(
      finals: [PastTournament(id: 't', name: 'Cup', players: 4)],
    ),
  );

  test('a badge is theirs once the count gets to its goal', () {
    expect(Badge.values.where((badge) => badge.isOf(player)), [
      Badge.finalist,
      Badge.firstWin,
      Badge.hatTrick,
      Badge.tenWins,
      Badge.highRoller,
      Badge.ladderClimber,
    ]);
    expect(Badge.regular.countOf(player), 24);
  });

  test('which games made a number', () {
    PastGame game(
      String id, {
      int rank = 1,
      GameKind kind = GameKind.doubleSix,
      DiceRecords dice = const DiceRecords(),
    }) => (
      record: GameRecord(
        id: id,
        game: kind,
        roomName: 'Friday',
        round: 1,
        rules: GameRules.fromMap(kind, const {}),
        finishedAt: DateTime(2026),
        players: [
          GameRecordPlayer(
            userId: 'me',
            name: 'Me',
            seat: 0,
            score: 1,
            rank: rank,
          ),
        ],
      ),
      dice: dice,
    );
    final games = [
      game('g1', rank: 2, dice: const DiceRecords(cancels: 1)),
      game('g2', dice: const DiceRecords(bestResult: 30, chains: 1)),
      game('g3', kind: GameKind.snakes),
      game('g4', rank: 2, dice: const DiceRecords(longestChain: 3, chains: 1)),
    ];
    for (final (which, ids) in [
      (PastGames.all, 'g1 g2 g3 g4'),
      (PastGames.wins, 'g2 g3'),
      (PastGames.streak, 'g2'),
      (PastGames.high, 'g2'),
      (PastGames.longChains, 'g4'),
      (PastGames.chains, 'g2 g4'),
      (PastGames.cancelled, 'g1'),
      (PastGames.snakesWins, 'g3'),
    ]) {
      final shown = games.where((game) => which.has(game, player));
      expect(shown.map((game) => game.record.id).join(' '), ids);
    }
  });
}
