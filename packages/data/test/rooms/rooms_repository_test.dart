import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

const _at = '2026-12-22T03:00:00+00:00';

Map<String, Object?> _room([Map<String, Object?> more = const {}]) => {
  'id': 'r1',
  'code': 'ABC123',
  'game': 'carrom',
  'name': 'Friday',
  'host_id': 'u1',
  'rules': {'players': 4, 'to': 25, 'timer': 20},
  'state': {
    'rematch': ['u2'],
  },
  'status': 'playing',
  'kind': 'casual',
  'round': 2,
  'max_players': 4,
  'turn_seat': 1,
  'turn_deadline': '2026-12-22T08:00:20+05:00',
  'updated_at': _at,
  'stake': 100,
  'pot': 200,
  'is_public': false,
  ...more,
};

Map<String, Object?> _summary(String game) => {
  'id': 'r-$game',
  'code': 'ABC123',
  'name': 'Room',
  'game': game,
  'status': 'lobby',
  'kind': 'casual',
  'host_id': 'u1',
  'players': 2,
  'updated_at': _at,
};

void main() {
  late List<http.Request> sent;

  SupabaseRoomsRepository answering(Object? Function(String call) answer) {
    sent = [];
    return SupabaseRoomsRepository(
      fakeBackend((request) async {
        sent.add(request);
        return json(request, answer(request.url.pathSegments.last));
      }),
    );
  }

  group('the cards of a player', () {
    Map<String, Object?> row([Map<String, Object?> more = const {}]) => {
      ..._room({
        'game': 'rung',
        'rules': {'sir': 1, 'to': 0, 'timer': 20},
        'state': {
          'n': [5, 5, 5, 5],
        },
        ...more,
      }),
      'players': <Object?>[],
      'last_move': <Object?>[],
      'newest': <Object?>[],
    };

    test('come beside what everyone sees', () async {
      final own = {
        'h': {
          '1': ['AS'],
        },
      };
      final rooms = answering((_) => row({'my_cards': own}));
      final room = (await rooms.load('abc123')).value!.room;
      expect(sent.single.url.queryParameters['select'], contains('my_cards'));
      expect(room.state['own'], own);
      expect(room.state['n'], hasLength(4));
    });

    test('are nothing for who watches', () async {
      final rooms = answering((_) => row({'my_cards': null}));
      expect(
        (await rooms.load('abc123')).value!.room.state,
        isNot(contains('own')),
      );
    });

    test('a server from before them is asked again without', () async {
      var asked = 0;
      final rooms = SupabaseRoomsRepository(
        fakeBackend((request) async {
          asked++;
          return request.url.queryParameters['select']!.contains('my_cards')
              ? json(request, {
                  'code': '42703',
                  'message': 'column game_rooms.my_cards does not exist',
                }, 400)
              : json(request, row());
        }),
      );
      expect((await rooms.load('abc123')).value!.room.code, 'ABC123');
      expect(asked, 2);
      // It is not asked for what it doesn't know a second time.
      await rooms.load('abc123');
      expect(asked, 3);
    });
  });

  test('creates a room with the rules in their stored form', () async {
    final rooms = answering((_) => 'ABC123');
    final code = await rooms.create(
      const GameRules.carrom(players: 4),
      name: 'Friday',
    );
    expect(code.value, 'ABC123');
    expect(bodyOf(sent.single), {
      'p_game': 'carrom',
      'p_name': 'Friday',
      'p_rules': {'players': 4, 'to': 0, 'timer': 20},
    });
  });

  test('knows the bots and the games they play', () async {
    Future<RoomBots?> bots({required bool enabled}) async => (await answering(
      (table) => table == 'bot_config'
          ? {
              'enabled': enabled,
              'games': ['double_six', 'chess'],
              'max_per_room': 3,
            }
          : [
              {'user_id': 'b1'},
              {'user_id': 'b2'},
            ],
    ).bots()).value;

    expect(
      await bots(enabled: true),
      const RoomBots(
        ids: {'b1', 'b2'},
        games: {GameKind.doubleSix},
        mostPerRoom: 3,
      ),
    );
    final off = await bots(enabled: false);
    expect(off?.games, isEmpty);
    expect(off?.isBot('b1'), isTrue);
  });

  test('loads a room with its players and newest move', () async {
    final rooms = answering(
      (_) => [
        _room({
          'players': [
            {'user_id': 'u1', 'name': 'Ali', 'seat': 0, 'score': 3},
            {
              'user_id': 'u2',
              'name': 'Sara',
              'seat': 1,
              'score': 5,
              'missed': 1,
              'forfeit': true,
            },
          ],
          'last_move': [
            {
              'id': 41,
              'kind': 'roll',
              'round': 2,
              'seat': 0,
              'user_id': 'u1',
              'created_at': _at,
              'data': {'n': 6},
            },
          ],
          'newest': [
            {'id': 43},
            {'id': 41},
          ],
        }),
      ],
    );
    final snapshot = (await rooms.load(' abc123 ')).value!;

    expect(sent.first.url.queryParameters['code'], 'eq.ABC123');
    expect(snapshot.room.rules, const GameRules.carrom(players: 4, target: 25));
    expect(snapshot.room.turnDeadline, DateTime.utc(2026, 12, 22, 3, 0, 20));
    expect(snapshot.room.ready, {'u2'});
    expect(snapshot.turnPlayer?.name, 'Sara');
    expect(snapshot.player('u2')?.forfeited, isTrue);
    expect(snapshot.lastMove?.id, 41);
    expect(snapshot.newestEvents, [43, 41]);
    expect(sent, hasLength(1));
  });

  test('a closed room loads as nothing', () async {
    final rooms = answering((_) => <Object?>[]);
    expect((await rooms.load('ABC123')).value, isNull);
  });

  test('asks only for the events it missed', () async {
    final rooms = answering((_) => <Object?>[]);
    expect((await rooms.events('r1', after: 41)).value, isEmpty);
    expect(sent.single.url.queryParameters['id'], 'gt.41');
  });

  test("leaves out a game this version doesn't have", () async {
    final rooms = answering((_) => [_summary('chess'), _summary('kat')]);
    final mine = (await rooms.mine()).value;
    expect(mine.map((r) => r.game), [GameKind.kat]);
    expect(bodyOf(sent.single)['p_status'], ['lobby', 'playing']);
  });

  test('a server from before Ludo is asked without the games', () async {
    sent = [];
    final rooms = SupabaseRoomsRepository(
      fakeBackend((request) async {
        sent.add(request);
        return bodyOf(request).containsKey('p_games')
            ? json(request, {'code': 'PGRST202', 'message': 'No function'}, 404)
            : json(request, 'ABC123');
      }),
    );
    expect((await rooms.join('abc123')).value, 'ABC123');
    expect(sent.map(bodyOf), [
      {'p_code': 'abc123', 'p_games': GameKind.ids},
      {'p_code': 'abc123'},
    ]);
  });

  test('reads what the server says about a loading board', () async {
    const answers = {
      'go': BoardReady.go,
      'wait': BoardReady.wait,
      'cancelled': BoardReady.cancelled,
      'gone': BoardReady.over,
      'finished': BoardReady.over,
    };
    for (final MapEntry(:key, :value) in answers.entries) {
      final rooms = answering((_) => key);
      expect((await rooms.boardReady('r1')).value, value, reason: key);
    }
  });

  test('a rematch says whether it started', () async {
    expect((await answering((_) => 'asked').rematch('r1')).value, isFalse);
    expect((await answering((_) => 'started').rematch('r1')).value, isTrue);
  });

  test("the server's refusal comes back as a rule failure", () async {
    final rooms = SupabaseRoomsRepository(
      fakeBackend(
        (request) async => json(request, {
          'code': 'P0001',
          'message': 'This room is full',
        }, 400),
      ),
    );
    final failure = (await rooms.join('ABC123')).failure;
    expect(failure, isA<RuleFailure>());
    expect(failure.message, 'This room is full');
  });
}
