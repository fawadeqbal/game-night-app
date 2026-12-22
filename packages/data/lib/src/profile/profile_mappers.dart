import 'package:gn_data/src/progress/supabase_progress_repository.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/tournaments/tournament_mappers.dart';
import 'package:gn_domain/gn_domain.dart';

Profile profileFromJson(Json json) => Profile(
  userId: json.text('user_id'),
  name: json.text('name'),
  friendCode: json.text('friend_code'),
  photo: json.textOrNull('avatar_path'),
);

/// A relation the app doesn't know shows as none.
Relation relationOf(Object? value) =>
    Relation.values.asNameMap()[value] ?? Relation.none;

PlayerProfile playerProfileFromJson(Json json) {
  final stats = asJson(json['stats']);
  final dice = asJson(json['dice']);
  final tournaments = asJson(json['tournaments']);
  final byGame = asJson(json['by_game']);
  return PlayerProfile(
    userId: json.text('user_id'),
    name: json.text('name'),
    photo: json.textOrNull('avatar_path'),
    since: json.time('since'),
    relation: relationOf(json['relation']),
    gamesTogether: json.integer('games_together'),
    all: _record(asJson(json['all'])),
    withOthers: _record(stats),
    lastPlayed: stats.timeOrNull('last_played'),
    byGame: {
      for (final MapEntry(:key, :value) in byGame.entries)
        ?GameKind.fromId(key): _stats(asJson(value)),
    },
    dice: diceRecordsFromJson(dice),
    winStreak: json.integer('streak'),
    winStreakGames: asValues(json['streak_ids']),
    recent: asList(
      json['recent'],
      (row) => RecentGame(
        id: row.text('id'),
        game: gameOf(row),
        rank: row.integer('rank'),
        players: row.integer('players'),
        score: row.integer('score'),
        at: row.time('at'),
      ),
      where: knowsGame,
    ),
    tournaments: TournamentRecord(
      played: tournaments.integer('played'),
      won: asList(tournaments['titles'], _tournament),
      finals: asList(tournaments['finals'], _tournament),
      semifinals: asList(tournaments['semi_list'], _tournament),
      all: asList(tournaments['list'], _tournament),
    ),
  );
}

/// Of all games or of one: the names are the same.
DiceRecords diceRecordsFromJson(Json json) => DiceRecords(
  bestResult: json.integer('best_result'),
  bestResultGameId: json.textOrNull('best_result_id'),
  longestChain: json.integer('longest_chain'),
  chains: json.integer('chains'),
  cancels: json.integer('cancels'),
);

PlayRecord _record(Json json) =>
    PlayRecord(games: json.integer('games'), wins: json.integer('wins'));

GameStats _stats(Json json) => GameStats(
  record: _record(json),
  best: json.integer('best'),
  average: (json['avg'] as num?)?.toDouble() ?? 0,
  points: json.integer('points'),
  bestGameId: json.textOrNull('best_id'),
);

PastTournament _tournament(Json row) => PastTournament(
  id: row.text('id'),
  name: row.text('name'),
  players: row.integer('players'),
  at: row.timeOrNull('at'),
  champion: row.textOrNull('champion'),
  outInRound: row['out_round'] as int?,
  rounds: row['rounds'] as int?,
  format: pastFormatOf(row['format']),
  isRunning: row['status'] == 'playing',
);

/// A tier the app doesn't know shows as none.
RankTier? tierOf(Object? value) => RankTier.values.asNameMap()[value];

SeasonMedal medalFromRow(Json row) =>
    SeasonMedal(season: row.text('season'), place: row.integer('place'));

PlayerLook lookFromRow(Json row) => PlayerLook(
  userId: row.text('user_id'),
  frame: row.text('frame'),
  title: row.text('title'),
  dice: row.text('dice'),
  level: row.integer('level'),
  championships: row.integer('champs'),
  tier: tierOf(row['tier']),
  medals: asList(row['medals'], medalFromRow),
  clubTag: row.textOrNull('club'),
);

PlayerStanding standingFromJson(Json json) => PlayerStanding(
  balance: moneyFromJson(json),
  place: json.integer('rank'),
  players: json.integer('players'),
  itemsOwned: json.integer('owned'),
  rankedPoints: json['ranked'] as int?,
);

HeadToHead headToHeadFromJson(Json json) => HeadToHead(
  games: json.integer('games'),
  mine: json.integer('me'),
  theirs: json.integer('them'),
  level: json.integer('level'),
);
