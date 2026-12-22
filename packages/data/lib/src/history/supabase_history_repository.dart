import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/profile/profile_mappers.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/sync/answer_rules.dart';
import 'package:gn_data/src/tournaments/tournament_mappers.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseHistoryRepository implements HistoryRepository {
  const SupabaseHistoryRepository(this._backend);

  /// Everything but the moves, which are large and only a replay needs.
  static const _listed =
      'id, game, room_name, round, rules, players, started_at, finished_at, '
      'stake, mode';

  final Backend _backend;

  @override
  Stream<List<GameRecord>> watchMine() => _backend.copies!.games.watch().map(
    (games) => [
      for (final game in games)
        if (knowsGame(game.body)) gameRecordFromJson(game.body),
    ],
  );

  @override
  Future<Result<List<GameRecord>>> mine({
    DateTime? before,
    int limit = 50,
  }) async => (await page(
    before: before,
    limit: limit,
  )).map((rows) => asList(rows, gameRecordFromJson, where: knowsGame));

  /// The same page as the server sent it, for the sync.
  Future<Result<List<Json>>> page({DateTime? before, int limit = 50}) =>
      _backend.guard(() async {
        var query = _backend.client.from('game_results').select(_listed);
        if (before != null) {
          query = query.lt('finished_at', before.toUtc().toIso8601String());
        }
        return await query.order('finished_at', ascending: false).limit(limit);
      });

  @override
  Future<Result<GameRecord?>> game(String id) async {
    final result = await _backend.rpc(
      'game_card',
      params: {'p_id': id},
      decode: (json) => json == null ? null : gameRecordFromJson(asJson(json)),
    );
    final games = _backend.copies?.games;
    if (games == null ||
        result.fold((_) => true, (f) => f is! NetworkFailure)) {
      return result;
    }
    final saved = await games.read(id);
    if (saved == null) return result;
    unawaited(games.touchReplay(id));
    return Ok(gameRecordFromJson({...saved.body, 'moves': saved.moves}));
  }

  /// What the server has at most.
  static const _pastGames = 200;

  @override
  Future<Result<List<PastGame>>> ofPlayer(String userId) =>
      _backend.guard(() async {
        final params = {'p_user': userId, 'p_limit': _pastGames};
        final client = _backend.client;
        final [games, people] = await Future.wait([
          client.rpc<Object?>('player_games2', params: params),
          client.rpc<Object?>('player_game_people', params: params),
        ]);
        final playersOf = Map.fromEntries(
          asList(people, (row) => MapEntry(row.text('id'), row['people'])),
        );
        return asList(
          games,
          (row) => (
            record: gameRecordFromJson({
              ...row,
              'players': playersOf[row.text('id')],
            }),
            dice: diceRecordsFromJson(row),
          ),
          where: (row) => knowsGame(row) && playersOf.containsKey(row['id']),
        );
      });

  @override
  Future<Result<GameRecord?>> ofRoom(String roomId, {required int round}) =>
      _backend.guard(() async {
        final row = await _backend.client
            .from('game_results')
            .select()
            .eq('room_id', roomId)
            .eq('round', round)
            .maybeSingle();
        if (row == null) return null;
        final record = gameRecordFromJson(row);
        if (_backend.copies case final copies?) {
          final me = _backend.playerId;
          unawaited(copies.write(me, me, () => copies.keepReplay(row, me)));
          copies.changed(afterGame);
        }
        return record;
      });

  @override
  Future<Result<List<GameRecord>>> earlierIn(
    String roomId, {
    required int round,
    int limit = 5,
  }) => _backend.guard(
    () async => asList(
      await _backend.client
          .from('game_results')
          .select(_listed)
          .eq('room_id', roomId)
          .lte('round', round)
          .order('finished_at', ascending: false)
          .limit(limit),
      gameRecordFromJson,
      where: knowsGame,
    ),
  );

  @override
  Future<Result<DiceFairness>> diceFairness({GameKind? game, int days = 30}) =>
      _backend.rpc(
        'dice_stats',
        params: {'p_game': game?.id, 'p_days': days},
        decode: (answer) {
          final json = asJson(answer);
          return DiceFairness(
            everyone: asValues(json['all']),
            mine: asValues(json['mine']),
            days: json.integer('days'),
          );
        },
      );
}

/// Reads a `game_results` row or a `game_card`, which has the same names.
GameRecord gameRecordFromJson(Json json) {
  final game = gameOf(json);
  final match = asJsonOrNull(json['match']);
  final (name, stake) = _nameOf(json);
  return GameRecord(
    id: json.text('id'),
    game: game,
    roomName: name,
    round: json.integer('round'),
    rules: GameRules.fromMap(game, asJsonOrNull(json['rules']) ?? const {}),
    players: asList(json['players'], _player)
      ..sort((a, b) => a.rank == b.rank ? a.seat - b.seat : a.rank - b.rank),
    startedAt: json.timeOrNull('started_at'),
    finishedAt: json.time('finished_at'),
    moves: json['moves'] as List?,
    stake: stake,
    mode: RecordMode.values.asNameMap()[json['mode']] ?? _modeOf(name, stake),
    match: match == null
        ? null
        : GameRecordMatch(
            tournamentId: match.text('tournament_id'),
            tournament: match.text('tournament'),
            round: match.integer('round'),
            rounds: match.integer('rounds'),
            format: pastFormatOf(match['format']),
          ),
  );
}

/// The room's name and the stake. A coin table once kept its stake in the name.
(String, int) _nameOf(Json json) {
  final name = json.text('room_name');
  final old = RegExp(r'^(Quick match) · (\d+) coins$').firstMatch(name);
  return old == null
      ? (name, json.integer('stake'))
      : (old[1]!, int.parse(old[2]!));
}

/// What the name tells of games from before the mode was kept.
RecordMode? _modeOf(String name, int stake) => switch (name) {
  'Quick match' => stake > 0 ? RecordMode.coins : RecordMode.friendly,
  'Ranked match' => RecordMode.ranked,
  _ when _stage.hasMatch(name) => RecordMode.tournament,
  _ => null,
};

final _stage = RegExp(
  r' · (Final|Semi-final|Quarter-final|Round \d+|Matchday \d+)$',
);

GameRecordPlayer _player(Json json) => GameRecordPlayer(
  userId: json.text('user_id'),
  name: json.text('name'),
  seat: json.integer('seat'),
  score: json.integer('score'),
  rank: json.integer('rank'),
  hasLeft: json.flag('forfeit'),
  results: asValues(json['results']),
);
