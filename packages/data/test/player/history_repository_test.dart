import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

Map<String, Object?> _player(String id, int seat, int rank) => {
  'user_id': id,
  'name': id,
  'seat': seat,
  'score': 12,
  'rank': rank,
  'results': [
    {'b': 1, 'c': 'w'},
  ],
};

final Map<String, Object?> _game = {
  'id': 'g1',
  'game': 'carrom',
  'room_name': 'Friday',
  'round': 1,
  'rules': {'to': 25, 'timer': 20, 'players': 4},
  'players': [
    _player('b', 1, 2),
    _player('c', 2, 1),
    _player('d', 3, 2),
    _player('a', 0, 1),
  ],
  'started_at': null,
  'finished_at': '2026-12-21T23:00:46.889806+00:00',
  'stake': 0,
};

void main() {
  late http.Request sent;

  SupabaseHistoryRepository answering(Object? answer) =>
      SupabaseHistoryRepository(
        fakeBackend((request) async {
          sent = request;
          return json(request, answer);
        }),
      );

  test('lists games best player first, without their moves', () async {
    final history = answering([
      _game,
      {..._game, 'game': 'chess'},
    ]);
    final games = await history.mine(before: DateTime.utc(2026, 12, 22));
    expect(games.value.single.players.map((p) => p.userId), 'acbd'.split(''));
    expect(games.value.single.rules, isA<CarromRules>());
    final asked = sent.url.queryParameters;
    expect(asked['select'], isNot(contains('moves')));
    expect(asked['finished_at'], 'lt.2026-12-22T00:00:00.000Z');
  });

  test('opens one game with its moves and its tournament', () async {
    final card = await answering({
      ..._game,
      'moves': [
        [1, 2],
      ],
      'match': {
        'tournament_id': 't1',
        'tournament': 'Cup',
        'round': 2,
        'rounds': 3,
        'format': 'league',
      },
    }).game('g1');
    expect(card.value?.moves, hasLength(1));
    expect(card.value?.match?.tournament, 'Cup');
    expect(card.value?.match?.format, TournamentFormat.league);
  });

  test("a game that can't be seen is nothing, not an error", () async {
    expect((await answering(null).game('g1')).value, isNull);
  });

  test('how a game was set up, also before the server said so', () async {
    for (final (name, mode, stake, expected, coins) in [
      ('Friday', 'ranked', 0, RecordMode.ranked, 0),
      ('Quick match', 'coins', 500, RecordMode.coins, 500),
      ('Quick match · 100 coins', null, 0, RecordMode.coins, 100),
      ('Quick match', null, 0, RecordMode.friendly, 0),
      ('Ranked match', null, 0, RecordMode.ranked, 0),
      ('Friday', null, 0, null, 0),
    ]) {
      final game = (await answering({
        ..._game,
        'room_name': name,
        'mode': mode,
        'stake': stake,
      }).game('g1')).value!;
      expect((game.mode, game.stake), (expected, coins), reason: name);
    }
  });

  test("a player's games come with everyone who played", () async {
    final history = SupabaseHistoryRepository(
      fakeBackend((request) async {
        return json(
          request,
          request.url.path.endsWith('player_games2')
              ? [
                  for (final id in ['g1', 'nobody'])
                    {
                      'id': id,
                      'game': 'double_six',
                      'room_name': 'Friday',
                      'finished_at': _game['finished_at'],
                      'rank': 1,
                      'score': 34,
                      'players': 2,
                      'best_result': 31,
                      'longest_chain': 2,
                      'chains': 1,
                      'cancels': 0,
                      'mode': 'ranked',
                      'stake': 0,
                    },
                ]
              : [
                  {
                    'id': 'g1',
                    'people': [_player('b', 1, 2), _player('a', 0, 1)],
                  },
                ],
        );
      }),
    );
    final (:record, :dice) = (await history.ofPlayer('a')).value.single;
    expect(record.players.map((p) => p.name), ['a', 'b']);
    expect(record.mode, RecordMode.ranked);
    expect(dice.bestResult, 31);
  });
}
