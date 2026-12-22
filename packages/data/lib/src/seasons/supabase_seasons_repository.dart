import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/profile/profile_mappers.dart';
import 'package:gn_data/src/progress/supabase_progress_repository.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseSeasonsRepository implements SeasonsRepository {
  const SupabaseSeasonsRepository(this._backend);

  final Backend _backend;

  @override
  Kept<RankedSeason> current() => _backend.kept(
    'my_ranked',
    decode: (answer) {
      final json = asJson(answer);
      return RankedSeason(
        season: json.text('season'),
        daysLeft: json.integer('days_left'),
        points: json.integer('points'),
        bestPoints: json.integer('best'),
        record: _record(json),
        tier: _tier(json),
        place: json['place'] as int?,
        players: json.integer('players'),
        medals: asList(json['awards'], medalFromRow),
      );
    },
  );

  @override
  Kept<List<SeasonRow>> standings({
    String? season,
    bool friendsOnly = false,
    int limit = 100,
  }) => _backend.kept(
    'season_standings',
    params: {'p_season': season, 'p_friends': friendsOnly, 'p_limit': limit},
    decode: (json) => asList(json, _row),
  );

  @override
  Kept<List<PastSeason>> history({int limit = 12}) => _backend.kept(
    'season_history',
    params: {'p_limit': limit},
    decode: (json) => asList(json, (row) {
      final season = row.text('season');
      // `mine` is there when the season paid, `me` when they only played.
      final result = asJsonOrNull(row['mine']) ?? asJsonOrNull(row['me']);
      return PastSeason(
        season: season,
        players: row.integer('players'),
        podium: asList(row['top'], _row),
        mine: result == null ? null : _result({...result, 'season': season}),
      );
    }),
  );

  @override
  Kept<SeasonRules> rules() => _backend.kept(
    'season_rules',
    fetch: () async {
      final (rewards, config) = await (
        _backend.client.from('season_rewards').select(),
        _backend.client
            .from('season_config')
            .select('min_games, carry_pct, carry_max')
            .single(),
      ).wait;
      return {...config, 'rewards': rewards};
    },
    decode: (answer) {
      final json = asJson(answer);
      return SeasonRules(
        rewards: Map.fromEntries(
          asList(
            json['rewards'],
            (row) => MapEntry(_tier(row), moneyFromJson(row)),
          ),
        ),
        minGames: json.integer('min_games'),
        carryPercent: json.integer('carry_pct'),
        carryMost: json.integer('carry_max'),
      );
    },
  );

  @override
  Future<Result<List<SeasonResult>>> news() =>
      _backend.rpc('season_news', decode: (json) => asList(json, _result));

  @override
  Kept<List<LeaderboardRow>> leaderboard(
    GameKind game, {
    DateTime? since,
    LeaderboardScope scope = LeaderboardScope.all,
    int? results,
  }) => _backend.kept(
    'leaderboard',
    params: {
      'p_game': game.id,
      'p_since': since?.toUtc().toIso8601String(),
      'p_scope': scope.name,
      'p_results': results,
    },
    decode: (json) => asList(
      json,
      (row) => LeaderboardRow(
        userId: row.text('user_id'),
        name: row.text('name'),
        record: _record(row),
        best: row.integer('best'),
        average: (row['avg_score']! as num).toDouble(),
        points: row.integer('points'),
        isMe: row.flag('is_me'),
        lastPlayed: row.timeOrNull('last_played'),
      ),
    ),
  );

  @override
  Kept<Map<int, int>> doubleSixLengths() => _backend.kept(
    'leaderboard_results',
    params: {'p_game': GameKind.doubleSix.id},
    decode: (json) => Map.fromEntries(
      asList(
        json,
        (row) => MapEntry(row.integer('results'), row.integer('games')),
      ),
    ),
  );
}

PlayRecord _record(Json json) =>
    PlayRecord(games: json.integer('games'), wins: json.integer('wins'));

RankTier _tier(Json json) => tierOf(json['tier']) ?? RankTier.bronze;

SeasonRow _row(Json row) => SeasonRow(
  place: row.integer('place'),
  userId: row.text('user_id'),
  name: row.text('name'),
  points: row.integer('points'),
  tier: tierOf(row['tier']),
  record: _record(row),
  isMe: row.flag('is_me'),
  isFriend: row.flag('is_friend'),
);

SeasonResult _result(Json json) => SeasonResult(
  season: json.text('season'),
  points: json.integer('points'),
  tier: _tier(json),
  games: json.integer('games'),
  reward: moneyFromJson(json),
  place: json['place'] as int?,
);
