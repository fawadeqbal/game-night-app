import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/rooms/room_mappers.dart';
import 'package:gn_data/src/tournaments/tournament_mappers.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseOngoingRepository implements OngoingRepository {
  const SupabaseOngoingRepository(this._backend);

  final Backend _backend;

  static const _watchable = 2;

  @override
  Future<Result<List<Ongoing>>> now() => _backend.guard(() async {
    final me = _backend.playerId;
    if (me == null) return const [];
    final (rooms, matches) = await (_rooms(me), _matches()).wait;
    final mine = matches.where((row) => _sides(row).contains(me)).firstOrNull;
    return [
      if (mine != null)
        Ongoing.match(
          tournamentCode: asJson(mine['tournaments']).text('code'),
          stage: _stage(mine),
          isStarted: mine['status'] == MatchStatus.playing.name,
        )
      else
        ...rooms.take(1).map(ongoingRoomFromRow),
      ...matches
          .where((row) => row['status'] == MatchStatus.playing.name)
          .where((row) => row['room_id'] != null && !_sides(row).contains(me))
          .take(_watchable)
          .map(
            (row) => Ongoing.watch(
              matchId: row.text('id'),
              stage: _stage(row),
              first: row.textOrNull('p1_name') ?? '',
              second: row.textOrNull('p2_name') ?? '',
            ),
          ),
    ];
  });

  /// Rooms the player is still in, the latest first. One they gave up goes on
  /// without them.
  Future<List<Json>> _rooms(String me) async {
    final rows = await _backend.client
        .from('room_players')
        .select('game_rooms!inner(id,code,name,game,status,kind,updated_at)')
        .eq('user_id', me)
        .eq('forfeit', false)
        .inFilter('game_rooms.status', [
          RoomStatus.lobby.name,
          RoomStatus.playing.name,
        ]);
    return asList(
        rows,
        (row) => asJson(row['game_rooms']),
      ).where(knowsGame).toList()
      ..sort((a, b) => b.time('updated_at').compareTo(a.time('updated_at')));
  }

  /// Matches going on in the player's tournaments. The server shows no others.
  Future<List<Json>> _matches() async => asList(
    await _backend.client
        .from('tournament_matches')
        .select(
          'id,round,status,p1_id,p2_id,p1_name,p2_name,room_id,'
          'tournaments!inner(code,name,rounds,format)',
        )
        .inFilter('status', [MatchStatus.ready.name, MatchStatus.playing.name]),
    (row) => row,
  );

  static List<Object?> _sides(Json match) => [match['p1_id'], match['p2_id']];

  static MatchStage _stage(Json match) {
    final tournament = asJson(match['tournaments']);
    return MatchStage(
      tournament: tournament.text('name'),
      format: formatOf(tournament['format']),
      round: match.integer('round'),
      rounds: tournament.integer('rounds'),
    );
  }
}
