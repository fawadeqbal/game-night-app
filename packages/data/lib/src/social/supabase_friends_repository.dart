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
  Kept<List<Person>> all() => _backend.kept('friends_list', decode: _people);

  @override
  Kept<List<Person>> suggestions() =>
      _backend.kept('friend_suggestions', decode: _people);

  @override
  Future<Result<List<Person>>> search(String name) =>
      _backend.rpc('player_search', params: {'p_q': name}, decode: _people);

  @override
  Future<Result<Person?>> byCode(String code) => _backend.rpc(
    'friend_code_preview',
    params: {'p_code': code},
    decode: (json) => json == null ? null : _person(asJson(json)),
  );

  @override
  Future<void> request(String userId, {required String name}) => _backend.act(
    'friend_request',
    {'p_user': userId},
    show: (copies) async {
      await copies.editRows('friends_list', (rows) {
        final known = rows.any((row) => row['user_id'] == userId);
        return [
          for (final row in rows)
            row['user_id'] == userId && row['relation'] == 'received'
                ? {...row, 'relation': 'friend'}
                : row,
          if (!known)
            {
              'user_id': userId,
              'name': name,
              'relation': 'sent',
              'games_together': 0,
            },
        ];
      });
      await copies.removeRow('friend_suggestions', 'user_id', userId);
    },
  );

  @override
  Future<void> respond(String friendshipId, {required bool accept}) =>
      _backend.act(
        'friend_respond',
        {'p_id': friendshipId, 'p_accept': accept},
        show: (copies) => accept
            ? copies.editRows(
                'friends_list',
                (rows) => [
                  for (final row in rows)
                    row['friendship_id'] == friendshipId
                        ? {...row, 'relation': 'friend'}
                        : row,
                ],
              )
            : copies.removeRow('friends_list', 'friendship_id', friendshipId),
      );

  @override
  Future<void> remove(String userId) => _backend.act('friend_remove', {
    'p_user': userId,
  }, show: (copies) => copies.removeRow('friends_list', 'user_id', userId));

  @override
  Kept<List<Person>> blocked() =>
      _backend.kept('players_blocked', decode: _people);

  @override
  Future<Result<void>> block(String userId, {required bool isOn}) async {
    final result = await _backend.run('player_block', {
      'p_user': userId,
      'p_on': isOn,
    });
    if (result.isOk) {
      // It holds already, so a slow or lost answer here is no failure.
      await Future.wait([blocked().load(), all().load(), invites().load()]);
    }
    return result;
  }

  @override
  Future<void> declineInvite(String inviteId) => _backend.act(
    'invite_decline',
    {'p_id': inviteId},
    show: (copies) => copies.removeRow('game_invites', 'id', inviteId),
  );

  @override
  Future<void> dismissInvite(String inviteId) => _backend.act(
    'invite_dismiss',
    {'p_id': inviteId},
    show: (copies) => copies.editRows(
      'game_invites',
      (rows) => [
        for (final row in rows)
          row['id'] == inviteId
              ? {...row, 'dismissed_at': row['created_at']}
              : row,
      ],
    ),
  );

  @override
  Kept<List<GameInvite>> invites() => _backend.kept(
    'game_invites',
    fetch: () => _backend.client
        .from('game_invites')
        .select()
        .eq('to_id', _backend.playerId!)
        .order('created_at', ascending: false)
        .limit(20),
    decode: (json) => asList(
      json,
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
    ),
  );

  @override
  Future<Result<void>> invite(String userId, {required String code}) =>
      _backend.run('invite_friend', {'p_to': userId, 'p_code': code});

  @override
  Kept<List<LiveGame>> gamesToWatch() => _backend.kept(
    'room_watch_list',
    params: {'p_games': GameKind.ids},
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

List<Person> _people(Object? json) => asList(json, _person);

Person _person(Json row) => Person(
  userId: row.text('user_id'),
  name: row.text('name'),
  relation: relationOf(row['relation']),
  gamesTogether: row.integer('games_together'),
  friendshipId: row.textOrNull('friendship_id'),
  since: row.timeOrNull('since'),
);
