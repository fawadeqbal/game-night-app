import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/remote/table_changes.dart';
import 'package:gn_data/src/tournaments/tournament_mappers.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseTournamentsRepository implements TournamentsRepository {
  const SupabaseTournamentsRepository(this._backend);

  final Backend _backend;

  @override
  Kept<List<TournamentSummary>> mine({int limit = 60}) => _backend.kept(
    'tournaments',
    fetch: () {
      final me = _backend.playerId!;
      return _backend.client
          .from('tournaments')
          .select(
            '*, total:tournament_players(count), '
            'me:tournament_players!inner(out_round), '
            'my_matches:tournament_matches(id), '
            'open_matches:tournament_matches(round)',
          )
          .eq('me.user_id', me)
          .or('p1_id.eq.$me,p2_id.eq.$me', referencedTable: 'my_matches')
          .inFilter('my_matches.status', ['ready', 'playing'])
          .inFilter('open_matches.status', ['ready', 'playing'])
          .order('updated_at', ascending: false)
          .limit(limit);
    },
    decode: (json) => asList(json, mySummaryFromRow, where: knowsGame),
  );

  @override
  Kept<List<TournamentSummary>> open({int limit = 40}) => _backend.kept(
    'public_tournaments',
    params: {'p_limit': limit},
    decode: (json) => asList(json, openSummaryFromJson, where: knowsGame),
  );

  @override
  Future<Result<TournamentDetail?>> byCode(String code) =>
      _backend.guard(() => _detail('code', code.trim().toUpperCase()));

  @override
  Future<Result<TournamentDetail?>> ofMatch(String matchId) =>
      _backend.guard(() async {
        final match = await _backend.client
            .from('tournament_matches')
            .select('tournament_id')
            .eq('id', matchId)
            .maybeSingle();
        return match == null
            ? null
            : await _detail('id', match.text('tournament_id'));
      });

  Future<TournamentDetail?> _detail(String column, String value) async {
    final row = await _backend.client
        .from('tournaments')
        .select(
          '*, players:tournament_players(*), matches:tournament_matches(*)',
        )
        .eq(column, value)
        .order('joined_at', referencedTable: 'players', ascending: true)
        .maybeSingle();
    return row == null ? null : detailFromRow(row);
  }

  @override
  Future<Result<TournamentDetail?>> card(String id) => _backend.rpc(
    'tournament_card',
    params: {'p_t': id},
    decode: (json) => json == null ? null : detailFromRow(asJson(json)),
  );

  @override
  Future<Result<TournamentPreview?>> preview(String code) => _backend.rpc(
    'tournament_preview',
    params: {'p_code': code},
    decode: (json) =>
        json == null ? null : tournamentPreviewFromJson(asJson(json)),
  );

  @override
  Future<Result<String>> create({
    required String name,
    required GameRules rules,
    required int maxPlayers,
    TournamentFormat format = TournamentFormat.knockout,
  }) => _backend.rpc(
    'tournament_new',
    params: {
      'p_name': name,
      'p_game': rules.game.id,
      'p_rules': rules.toMap(),
      'p_max': maxPlayers,
      'p_format': format.id,
    },
    decode: (json) => json! as String,
  );

  @override
  Future<Result<void>> join(String code) =>
      _backend.run('tournament_join', {'p_code': code});

  @override
  Future<Result<void>> leave(String id) => _run('tournament_leave', id);

  @override
  Future<Result<String>> matchRoom(String matchId) => _backend.rpc(
    'tournament_match_room',
    params: {'p_match': matchId},
    decode: (json) => json! as String,
  );

  @override
  Future<Result<String?>> openRoom(String matchId) => _backend.guard(() async {
    final room = await _backend.client
        .from('game_rooms')
        .select('code')
        .eq('match_id', matchId)
        .order('updated_at')
        .limit(1)
        .maybeSingle();
    return room?.text('code');
  });

  @override
  Future<Result<void>> update(
    String id, {
    required String name,
    required GameRules rules,
    required int maxPlayers,
  }) => _run('tournament_update', id, {
    'p_name': name,
    'p_rules': rules.toMap(),
    'p_max': maxPlayers,
  });

  @override
  Future<Result<void>> setPublic(String id, {required bool public}) =>
      _run('tournament_set_public', id, {'p_public': public});

  @override
  Future<Result<void>> setFee(String id, int fee) =>
      _run('tournament_set_fee', id, {'p_fee': fee});

  @override
  Future<Result<void>> schedule(String id, DateTime? at) => _backend.guard(
    // Not `run`: it leaves nulls out, and here null means no set time.
    () => _backend.client.rpc<void>(
      'tournament_schedule',
      params: {'p_t': id, 'p_at': at?.toUtc().toIso8601String()},
    ),
  );

  @override
  Future<Result<void>> start(String id) => _run('tournament_start', id);

  @override
  Future<Result<void>> remove(String id, String userId) =>
      _run('tournament_kick', id, {'p_user': userId});

  @override
  Future<Result<void>> award(String matchId, {required String winnerId}) =>
      _backend.run('tournament_award', {
        'p_match': matchId,
        'p_winner': winnerId,
      });

  @override
  Stream<void> changes(String id) => _backend.changesOf(const [
    (table: 'tournaments', column: 'id'),
    (table: 'tournament_players', column: 'tournament_id'),
    (table: 'tournament_matches', column: 'tournament_id'),
  ], id);

  Future<Result<void>> _run(String name, String id, [Json params = const {}]) =>
      _backend.run(name, {'p_t': id, ...params});
}
