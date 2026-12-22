import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import '../helpers.dart';

Map<String, Object?> _room(String id, String at, {String kind = 'casual'}) => {
  'game_rooms': {
    'id': id,
    'code': 'CODE$id',
    'name': 'Room $id',
    'game': 'carrom',
    'status': 'lobby',
    'kind': kind,
    'updated_at': at,
  },
};

Map<String, Object?> _match(
  String id,
  String first,
  String second, {
  String status = 'playing',
  String? room = 'r',
}) => {
  'id': id,
  'round': 2,
  'status': status,
  'p1_id': first,
  'p2_id': second,
  'p1_name': first,
  'p2_name': second,
  'room_id': room,
  'tournaments': {
    'code': 'CUP123',
    'name': 'Friday cup',
    'rounds': 3,
    'format': 'knockout',
  },
};

const _stage = MatchStage(
  tournament: 'Friday cup',
  format: TournamentFormat.knockout,
  round: 2,
  rounds: 3,
);

void main() {
  Future<Result<List<Ongoing>>> ask({
    List<Object?> rooms = const [],
    List<Object?> matches = const [],
  }) async {
    final backend = fakeBackend(
      (request) async => json(request, switch (request.url.path) {
        '/rest/v1/room_players' => rooms,
        '/rest/v1/tournament_matches' => matches,
        _ => sessionOf(userWithId('me')),
      }),
    );
    await backend.client.auth.signInAnonymously();
    return SupabaseOngoingRepository(backend).now();
  }

  test('offers the room that changed last', () async {
    final now = await ask(
      rooms: [
        _room('1', '2026-12-22T03:00:00Z'),
        _room('2', '2026-12-22T04:00:00Z', kind: 'quick'),
      ],
    );
    expect(now.value, const [
      Ongoing.room(
        id: '2',
        code: 'CODE2',
        name: 'Room 2',
        status: RoomStatus.lobby,
        kind: RoomKind.quick,
      ),
    ]);
  });

  test(
    "the player's own match comes before a room, then two to watch",
    () async {
      final now = await ask(
        rooms: [_room('1', '2026-12-22T03:00:00Z')],
        matches: [
          _match('a', 'Sara', 'Omar'),
          _match('b', 'me', 'Zain', status: 'ready', room: null),
          _match('c', 'Hina', 'Bilal', room: null),
          _match('d', 'Asad', 'Noor'),
          _match('e', 'Amna', 'Tariq'),
        ],
      );
      expect(now.value, const [
        Ongoing.match(
          tournamentCode: 'CUP123',
          stage: _stage,
          isStarted: false,
        ),
        Ongoing.watch(
          matchId: 'a',
          stage: _stage,
          first: 'Sara',
          second: 'Omar',
        ),
        Ongoing.watch(
          matchId: 'd',
          stage: _stage,
          first: 'Asad',
          second: 'Noor',
        ),
      ]);
      expect(_stage.roundsLeft, 1);
      expect(
        _stage.copyWith(format: TournamentFormat.league).roundsLeft,
        isNull,
      );
    },
  );
}
