import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/rooms/room_mappers.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:supabase/supabase.dart';

final class SupabaseRoomsRepository implements RoomsRepository {
  SupabaseRoomsRepository(this._backend);

  final Backend _backend;

  /// What this player holds in a game with cards. Only they get to read it. A
  /// server from before those games (0095) doesn't know it, and is asked again
  /// without.
  static const _myCards = 'my_cards, ';
  static const _noSuchColumn = '42703';
  bool _hasCards = true;

  @override
  Future<Result<String>> create(GameRules rules, {String name = ''}) =>
      _backend.rpc(
        'room_create',
        params: {
          'p_game': rules.game.id,
          'p_name': name,
          'p_rules': rules.toMap(),
        },
        decode: (json) => json! as String,
      );

  @override
  Future<Result<String>> join(String code) => _backend.rpc(
    'room_join',
    params: {'p_code': code, 'p_games': GameKind.ids},
    decode: (json) => json! as String,
  );

  @override
  Future<Result<RoomPreview?>> preview(String code) => _backend.rpc(
    'room_preview',
    params: {'p_code': code},
    decode: (json) => json == null ? null : previewFromJson(asJson(json)),
  );

  @override
  Future<Result<RoomSnapshot?>> load(String code) => _backend.guard(() async {
    try {
      return await _load(code);
    } on PostgrestException catch (error) {
      // The client gives some answers as they came, with the code in them.
      final isUnknown = '${error.code} $error'.contains(_noSuchColumn);
      if (!isUnknown || !_hasCards) rethrow;
      _hasCards = false;
      return _load(code);
    }
  });

  Future<RoomSnapshot?> _load(String code) async {
    final row = await _backend.client
        .from('game_rooms')
        .select(
          '*, ${_hasCards ? _myCards : ''}players:room_players(*), '
          'last_move:room_events(*), newest:room_events(id)',
        )
        .eq('code', code.trim().toUpperCase())
        .eq('last_move.kind', 'roll')
        .order('seat', referencedTable: 'players', ascending: true)
        .order('id', referencedTable: 'last_move', ascending: false)
        .limit(1, referencedTable: 'last_move')
        .order('id', referencedTable: 'newest', ascending: false)
        .limit(30, referencedTable: 'newest')
        .maybeSingle();
    return row == null ? null : snapshotFromRow(row);
  }

  @override
  Future<Result<List<RoomEvent>>> events(String roomId, {required int after}) =>
      _backend.guard(
        () async => asList(
          await _backend.client
              .from('room_events')
              .select()
              .eq('room_id', roomId)
              .gt('id', after)
              .order('id', ascending: true),
          eventFromRow,
        ),
      );

  @override
  Future<Result<List<RoomMessage>>> messages(String roomId, {int after = 0}) =>
      _backend.guard(() async {
        final rows = await _backend.client
            .from('room_messages')
            .select()
            .eq('room_id', roomId)
            .gt('id', after)
            .order('id', ascending: false)
            .limit(60);
        return asList(rows, messageFromRow).reversed.toList();
      });

  @override
  Future<Result<void>> say(String roomId, RoomMessageKind kind, String body) =>
      _run('room_say', roomId, {'p_kind': kind.name, 'p_body': body});

  @override
  Future<Result<List<RoomSummary>>> mine({
    Set<RoomStatus> statuses = const {RoomStatus.lobby, RoomStatus.playing},
    int limit = 20,
  }) => _backend.rpc(
    'my_rooms',
    params: {
      'p_status': [for (final s in statuses) s.name],
      'p_limit': limit,
      'p_games': GameKind.ids,
    },
    decode: (json) => asList(json, summaryFromRow, where: knowsGame),
  );

  @override
  Future<Result<List<OpenRoom>>> open({GameKind? game}) => _backend.rpc(
    'public_rooms',
    params: {'p_game': game?.id, 'p_games': GameKind.ids},
    decode: (json) => asList(json, openRoomFromRow, where: knowsGame),
  );

  @override
  Future<Result<RoomBots>> bots() => _backend.guard(() async {
    final (bots, config) = await (
      _backend.client.from('bot_settings').select('user_id'),
      _backend.client.from('bot_config').select().maybeSingle(),
    ).wait;
    return botsFromRows(bots, config);
  });

  @override
  Future<Result<void>> rename(String roomId, String name) =>
      _run('room_rename', roomId, {'p_name': name});

  @override
  Future<Result<void>> setRules(String roomId, GameRules rules) =>
      _run('room_update_rules', roomId, {'p_rules': rules.toMap()});

  @override
  Future<Result<void>> setStake(String roomId, int stake) =>
      _run('room_set_stake', roomId, {'p_stake': stake});

  @override
  Future<Result<void>> setPublic(String roomId, {required bool public}) =>
      _run('room_set_public', roomId, {'p_public': public});

  @override
  Future<Result<void>> addBot(String roomId) => _run('room_add_bot', roomId);

  @override
  Future<Result<void>> removeBot(String roomId, String botId) =>
      _run('room_remove_bot', roomId, {'p_bot': botId});

  @override
  Future<Result<void>> kick(String roomId, String userId) =>
      _run('room_kick', roomId, {'p_user': userId});

  @override
  Future<Result<void>> takeSeat(String roomId, int seat, {String? userId}) =>
      _run('room_take_seat', roomId, {'p_seat': seat, 'p_user': userId});

  @override
  Future<Result<void>> shuffleTeams(String roomId) =>
      _run('room_shuffle_teams', roomId);

  @override
  Future<Result<void>> start(String roomId) => _run('room_start', roomId);

  @override
  Future<Result<BoardReady>> boardReady(String roomId) => _backend.rpc(
    'room_loaded',
    params: {'p_room': roomId},
    // Anything else is the room's status, or 'gone': there's no game to wait for.
    decode: (json) =>
        BoardReady.values.asNameMap()[json! as String] ?? BoardReady.over,
  );

  @override
  Future<Result<bool>> rematch(String roomId) => _backend.rpc(
    'room_rematch',
    params: {'p_room': roomId},
    decode: (json) => json == 'started',
  );

  @override
  Future<Result<void>> reopen(String roomId) => _run('room_reopen', roomId);

  @override
  Future<Result<void>> leave(String roomId) => _run('room_leave', roomId);

  @override
  Future<Result<void>> forfeit(String roomId) => _run('room_forfeit', roomId);

  @override
  Future<Result<void>> close(String roomId) => _run('room_close', roomId);

  @override
  Future<Result<void>> here(String roomId, {required bool looking}) =>
      _run('room_here', roomId, {'p_on': looking});

  @override
  Future<Result<void>> imBack(String roomId) => _run('room_back', roomId);

  Future<Result<void>> _run(
    String name,
    String roomId, [
    Map<String, Object?> params = const {},
  ]) => _backend.run(name, {'p_room': roomId, ...params});
}
