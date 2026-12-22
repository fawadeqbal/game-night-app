import 'package:gn_domain/gn_domain.dart';

/// Someone who has played for a while and won a tournament.
PlayerProfile sampleProfile({
  String userId = 'sara',
  String name = 'Sara',
  Relation relation = Relation.friend,
}) => PlayerProfile(
  userId: userId,
  name: name,
  since: DateTime(2026, 7),
  relation: relation,
  gamesTogether: relation == Relation.me ? 0 : 7,
  all: const PlayRecord(games: 60, wins: 31),
  withOthers: const PlayRecord(games: 31, wins: 14),
  byGame: const {
    GameKind.doubleSix: GameStats(
      record: PlayRecord(games: 24, wins: 11),
      best: 41,
      average: 12.4,
      points: 298,
      bestGameId: 'g5',
    ),
  },
  dice: const DiceRecords(
    bestResult: 34,
    longestChain: 3,
    chains: 6,
    cancels: 1,
    bestResultGameId: 'g5',
  ),
  winStreak: 4,
  winStreakGames: const ['g5', 'g4'],
  recent: [
    for (final (i, rank) in const [1, 1, 2, 1, 3].indexed)
      RecentGame(
        id: 'g$i',
        game: GameKind.doubleSix,
        rank: rank,
        players: 4,
        score: 12,
        at: DateTime(2026, 12, 20 - i),
      ),
  ],
  tournaments: TournamentRecord(
    played: 3,
    won: [_cup],
    finals: [_lostFinal],
    all: [_cup, _lostFinal],
  ),
  lastPlayed: DateTime(2026, 12, 18),
);

/// A new player: nothing to show yet.
PlayerProfile freshProfile({String userId = 'ali', String name = 'Ali'}) =>
    PlayerProfile(
      userId: userId,
      name: name,
      since: DateTime(2026, 12, 20),
      relation: Relation.me,
      gamesTogether: 0,
      all: const PlayRecord(),
      withOthers: const PlayRecord(),
      byGame: const {},
      dice: const DiceRecords(),
      winStreak: 0,
      winStreakGames: const [],
      recent: const [],
      tournaments: const TournamentRecord(),
    );

final _cup = PastTournament(
  id: '0b5c2f0e-0000-4000-8000-000000000001',
  name: 'Winter cup',
  players: 8,
  at: DateTime(2026, 12, 12),
  champion: 'Sara',
);

final _lostFinal = PastTournament(
  id: '0b5c2f0e-0000-4000-8000-000000000002',
  name: 'Friday cup',
  players: 4,
  at: DateTime(2026, 11, 20),
  champion: 'Hina',
  outInRound: 2,
  rounds: 2,
);

const sampleStanding = PlayerStanding(
  balance: Money(coins: 12500, gems: 36),
  place: 3,
  players: 120,
  itemsOwned: 6,
  rankedPoints: 740,
);

const sampleLook = PlayerLook(
  userId: 'sara',
  level: 25,
  championships: 1,
  tier: RankTier.gold,
  clubTag: 'DICE',
  medals: [SeasonMedal(season: '2026-11', place: 2)],
);

const sampleBetween = HeadToHead(games: 7, mine: 4, theirs: 3, level: 25);
