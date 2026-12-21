import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/rooms/room_mappers.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseMatchmakingRepository implements MatchmakingRepository {
  const SupabaseMatchmakingRepository(this._backend);

  final Backend _backend;

  @override
  Future<Result<String>> find(
    GameKind game, {
    bool ranked = false,
    int stake = 0,
    SnakesLevel? level,
  }) => _backend.rpc(
    'quick_match',
    params: {
      'p_game': game.id,
      'p_ranked': ranked,
      'p_stake': stake,
      'p_level': level?.name,
    },
    decode: (json) => json! as String,
  );

  @override
  Future<Result<bool>> keepWaiting(String roomId) => _backend.rpc(
    'quick_alive',
    params: {'p_room': roomId},
    decode: (json) => json! as bool,
  );

  @override
  Future<Result<List<TableTraffic>>> tables(GameKind game) => _backend.rpc(
    'quick_tables',
    params: {'p_game': game.id},
    decode: (json) => asList(
      json,
      (row) => TableTraffic(
        stake: row.integer('stake'),
        waiting: row.integer('waiting'),
        playing: row.integer('playing'),
      ),
    ),
  );

  @override
  Future<Result<List<GameTraffic>>> traffic() => _backend.rpc(
    'live_counts',
    decode: (json) => asList(
      json,
      (row) => GameTraffic(
        game: gameOf(row),
        openRooms: row.integer('open_rooms'),
        searching: row.integer('searching'),
      ),
      where: knowsGame,
    ),
  );
}
