import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/profile/profile_mappers.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/remote/table_changes.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseFriendsRepository implements FriendsRepository {
  const SupabaseFriendsRepository(this._backend);

  final Backend _backend;

  @override
  Future<Result<List<Person>>> all() => _people('friends_list');

  @override
  Future<Result<List<Person>>> suggestions() => _people('friend_suggestions');

  @override
  Future<Result<List<Person>>> search(String name) =>
      _people('player_search', {'p_q': name});

  Future<Result<List<Person>>> _people(String name, [Json params = const {}]) =>
      _backend.rpc(
        name,
        params: params,
        decode: (json) => asList(json, _person),
      );

  @override
  Future<Result<Person?>> byCode(String code) => _backend.rpc(
    'friend_code_preview',
    params: {'p_code': code},
    decode: (json) => json == null ? null : _person(asJson(json)),
  );

  @override
  Future<Result<Relation>> request(String userId) => _backend.rpc(
    'friend_request',
    params: {'p_user': userId},
    decode: relationOf,
  );

  @override
  Future<Result<void>> respond(String friendshipId, {required bool accept}) =>
      _backend.run('friend_respond', {
        'p_id': friendshipId,
        'p_accept': accept,
      });

  @override
  Future<Result<void>> remove(String userId) =>
      _backend.run('friend_remove', {'p_user': userId});

  @override
  Future<Result<List<GameInvite>>> invites() => _backend.guard(() async {
    final rows = await _backend.client
        .from('game_invites')
        .select()
        .eq('to_id', _backend.client.auth.currentUser!.id)
        .order('created_at', ascending: false)
        .limit(20);
    return asList(
      rows,
      (row) => GameInvite(
        id: row.text('id'),
        fromId: row.text('from_id'),
        fromName: row.text('from_name'),
        isTournament: row['kind'] == 'tournament',
        code: row.text('code'),
        title: row.text('title'),
        at: row.time('created_at'),
        dismissed: row['dismissed_at'] != null,
      ),
    );
  });

  @override
  Future<Result<void>> invite(String userId, {required String code}) =>
      _backend.run('invite_friend', {'p_to': userId, 'p_code': code});

  @override
  Future<Result<void>> declineInvite(String inviteId) =>
      _backend.run('invite_decline', {'p_id': inviteId});

  @override
  Future<Result<void>> dismissInvite(String inviteId) =>
      _backend.run('invite_dismiss', {'p_id': inviteId});

  @override
  Future<Result<List<LiveGame>>> gamesToWatch() => _backend.rpc(
    'room_watch_list',
    decode: (json) => asList(
      json,
      (row) => LiveGame(
        roomId: row.text('room_id'),
        code: row.text('code'),
        roomName: row.text('name'),
        game: gameOf(row),
        kind: RoomKind.values.asNameMap()[row['kind']] ?? RoomKind.casual,
        players: asList(
          row['players'],
          (player) => RoomPlayer(
            userId: player.text('user_id'),
            name: player.text('name'),
            seat: player.integer('seat'),
          ),
        ),
        friendIds: asValues<String>(row['friend_ids']).toSet(),
        startedAt: row.timeOrNull('started_at'),
      ),
      where: knowsGame,
    ),
  );

  @override
  Stream<void> changes() => _backend.myChanges(const [
    (table: 'friendships', column: 'addressee_id'),
    (table: 'friendships', column: 'requester_id'),
    (table: 'game_invites', column: 'to_id'),
  ]);
}

Person _person(Json row) => Person(
  userId: row.text('user_id'),
  name: row.text('name'),
  relation: relationOf(row['relation']),
  gamesTogether: row.integer('games_together'),
  friendshipId: row.textOrNull('friendship_id'),
  since: row.timeOrNull('since'),
);
