import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

const _at = '2026-12-21T23:00:46.889806+00:00';

/// What the server answers for a player with one game.
const _profile = {
  'me': false,
  'all': {'wins': 3, 'games': 4},
  'dice': {
    'chains': 0,
    'cancels': 0,
    'best_result': 0,
    'longest_chain': 0,
    'best_result_id': null,
  },
  'name': 'Sara',
  'since': _at,
  'stats': {'wins': 1, 'games': 1, 'last_played': _at},
  'recent': [
    {
      'at': _at,
      'id': 'g1',
      'game': 'carrom',
      'rank': 1,
      'score': 12,
      'players': 2,
    },
  ],
  'streak': 1,
  'by_game': {
    'carrom': {
      'avg': 12.0,
      'best': 12,
      'wins': 1,
      'games': 1,
      'points': 12,
      'best_id': 'g1',
    },
    'chess': {'games': 5, 'wins': 5},
  },
  'user_id': 'u2',
  'relation': 'friend',
  'streak_ids': ['g1'],
  'avatar_path': 'u2/1.webp',
  'tournaments': {
    'list': <Object?>[],
    'semis': 0,
    'finals': <Object?>[],
    'played': 1,
    'titles': [
      {'id': 't1', 'name': 'Cup', 'at': _at, 'players': 8},
    ],
    'semi_list': <Object?>[],
  },
  'games_together': 2,
};

void main() {
  late List<http.Request> sent;

  setUp(() => sent = []);

  SupabaseProfileRepository answering(Object? answer) =>
      SupabaseProfileRepository(
        fakeBackend((request) async {
          sent.add(request);
          return json(request, answer);
        }),
      );

  test("reads another player's profile", () async {
    final player = (await answering(_profile).player('u2').load()).value!;
    expect(player.relation, Relation.friend);
    expect(player.all, const PlayRecord(games: 4, wins: 3));
    expect(player.withOthers, const PlayRecord(games: 1, wins: 1));
    expect(player.byGame.keys, [GameKind.carrom]);
    expect(player.byGame[GameKind.carrom]?.average, 12);
    expect(player.winStreakGames, ['g1']);
    expect(player.recent.single.game, GameKind.carrom);
    expect(player.tournaments.won.single.name, 'Cup');
  });

  test('looks are asked for once each, and only when there are any', () async {
    final profiles = answering([
      {
        'user_id': 'u1',
        'frame': 'gold',
        'title': 'none',
        'dice': 'classic',
        'champs': 2,
        'level': 7,
        'tier': 'silver',
        'medals': [
          {'season': '2026-11', 'place': 3},
        ],
        'club': 'ACE',
      },
    ]);
    expect((await profiles.looks(const [])).value, isEmpty);
    expect(sent, isEmpty);

    final looks = (await profiles.looks(['u1', 'u1', 'u2'])).value;
    expect(bodyOf(sent.single)['p_ids'], ['u1', 'u2']);
    expect(looks.keys, ['u1']);
    expect(looks['u1']?.tier, RankTier.silver);
    expect(looks['u1']?.medals.single.place, 3);
  });

  test('taking a photo off says so, then deletes the file', () async {
    final done = await answering(null).removePhoto('u1/1.webp');
    await pumpEventQueue();
    expect(done.isOk, isTrue);
    expect(sent.first.url.path, endsWith('/rpc/profile_set_avatar'));
    expect(bodyOf(sent.first), {'p_path': null});
    expect(sent.last.method, 'DELETE');
    expect(bodyOf(sent.last)['prefixes'], ['u1/1.webp']);
  });

  test('without a session a photo is not sent anywhere', () async {
    final saved = await answering(null).setPhoto(Uint8List(20));
    expect(saved.failure, isA<Failure>());
    expect(sent, isEmpty);
  });

  test('reports a player, leaving out what was not said', () async {
    final reported = await answering(true)
        .report('u2', ReportReason.spam, roomCode: 'ABC123');
    expect(reported.value, isTrue);
    expect(bodyOf(sent.single), {
      'p_user': 'u2',
      'p_reason': 'spam',
      'p_room': 'ABC123',
    });
  });
}
