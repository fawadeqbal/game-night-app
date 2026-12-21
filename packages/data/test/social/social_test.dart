import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

const _at = '2026-12-21T23:24:07.601541+00:00';

void main() {
  late http.Request sent;

  Backend answering(Object? answer) => fakeBackend((request) async {
    sent = request;
    return json(request, answer);
  });

  group('friends', () {
    test('lists friends and requests', () async {
      final people = (await SupabaseFriendsRepository(
        answering([
          {
            'friendship_id': 'f1',
            'user_id': 'u2',
            'name': 'Sara',
            'relation': 'received',
            'since': _at,
            'games_together': 3,
          },
        ]),
      ).all().load()).value;
      expect(people.single.relation, Relation.received);
      expect(people.single.friendshipId, 'f1');
      expect(people.single.gamesTogether, 3);
    });

    test('asking someone who already asked makes you friends', () async {
      final friends = SupabaseFriendsRepository(answering('friend'));
      expect((await friends.request('u2')).value, Relation.friend);
    });

    test('nobody has an unknown friend code', () async {
      final friends = SupabaseFriendsRepository(answering(null));
      expect((await friends.byCode('XXXXXX')).value, isNull);
    });

    test('nothing to follow while signed out', () {
      expect(SupabaseFriendsRepository(answering(null)).changes(), emitsDone);
    });
  });

  test('reads the inbox, with addresses the app can open', () async {
    final page = (await SupabaseNotificationsRepository(
      answering({
        'items': [
          {
            'at': _at,
            'id': 4,
            'cat': 'games',
            'body': 'Cup against a',
            'data': {'title': 'Cup'},
            'href': '#/t/8467C9',
            'kind': 'match_ready',
            'read': false,
            'title': 'Your match is ready',
          },
        ],
        'unread': {'games': 2},
      }),
    ).page(category: NotificationCategory.games)).value;
    expect(bodyOf(sent), {'p_cat': 'games', 'p_limit': 30});
    expect(page.items.single.path, '/t/8467C9');
    expect(page.unread[NotificationCategory.games], 2);
    expect(page.unread[NotificationCategory.news], 0);
  });

  test('marks an address read the way the server stores it', () async {
    await SupabaseNotificationsRepository(answering(null))
        .markPathRead('/t/8467C9');
    expect(bodyOf(sent), {'p_href': '#/t/8467C9'});
  });

  group('clubs', () {
    test('reads a club with its members', () async {
      final club = (await SupabaseClubsRepository(
        answering({
          'id': 'c1',
          'tag': 'ACE',
          'code': 'D7JQN9',
          'name': 'Aces',
          'month': '2026-12',
          'place': null,
          'emblem': 'lion',
          'events': [
            {
              'code': 'ABC123',
              'name': 'Derby',
              'game': 'kat',
              'status': 'finished',
              'club_a': '[ACE] Aces',
              'club_b': '[FOX] Foxes',
              'winner_club': 'c1',
              'mine': true,
            },
          ],
          'member': true,
          'points': 0,
          'members': [
            {
              'name': 'a',
              'role': 'owner',
              'wins': 0,
              'games': 0,
              'points': 0,
              'user_id': 'u1',
            },
          ],
          'my_club': 'c1',
          'owner_id': 'u1',
          'trophies': 1,
        }),
      ).club().load()).value!;
      expect(club.badge.emblem, ClubEmblem.lion);
      expect(club.badge.members, 1);
      expect(club.members.single.isOwner, isTrue);
      expect(club.events.single.winnerClubId, 'c1');
    });

    test('a challenge without a name still says so', () async {
      final code = await SupabaseClubsRepository(answering('ABC123'))
          .challenge('c2', const GameRules.kat());
      expect(code.value, 'ABC123');
      expect(bodyOf(sent), containsPair('p_name', null));
      expect(bodyOf(sent), containsPair('p_game', 'kat'));
    });
  });

  group('tournaments', () {
    test('reads the bracket in order and knows whose turn it is', () async {
      Map<String, Object?> match(int round, int slot, String status) => {
        'id': 'm$round$slot',
        'round': round,
        'slot': slot,
        'status': status,
        'p1_id': round == 1 ? 'u1' : null,
        'p1_name': round == 1 ? 'Ali' : null,
        'p2_id': null,
        'replays': 0,
        'walkover': false,
      };
      final cup = (await SupabaseTournamentsRepository(
        answering([
          {
            'id': 't1',
            'code': '8467C9',
            'name': 'Cup',
            'game': 'kat',
            'rules': {'v': 9},
            'host_id': 'u1',
            'status': 'playing',
            'max_players': 4,
            'rounds': 2,
            'format': 'knockout',
            'entry_fee': 100,
            'pot': 400,
            'is_public': true,
            'players': [
              {'user_id': 'u1', 'name': 'Ali', 'out_round': null},
              {'user_id': 'u2', 'name': 'Sara', 'out_round': 1},
            ],
            'matches': [
              match(2, 0, 'waiting'),
              match(1, 1, 'done'),
              match(1, 0, 'ready'),
            ],
          },
        ]),
      ).byCode('8467c9')).value!;
      expect(sent.url.queryParameters['code'], 'eq.8467C9');
      expect(cup.matches.map((m) => m.id), ['m10', 'm11', 'm20']);
      expect(cup.nextFor('u1')?.id, 'm10');
      expect(cup.nextFor('u2'), isNull);
      expect(cup.player('u2')?.outInRound, 1);
      expect(cup.tournament.clubs, isNull);
    });

    test('lists public tournaments', () async {
      final open = (await SupabaseTournamentsRepository(
        answering([
          {
            'fee': 0,
            'max': 4,
            'code': '8467C9',
            'game': 'kat',
            'host': 'a',
            'name': 'Cup',
            'rules': <String, Object?>{},
            'format': 'round_robin',
            'joined': true,
            'players': 2,
            'startsAt': null,
          },
        ]),
      ).open().load()).value;
      expect(open.single.tournament.format, TournamentFormat.roundRobin);
      expect(open.single.joined, isTrue);
    });

    test('clearing the start time sends a null', () async {
      final tournaments = SupabaseTournamentsRepository(answering(null));
      await tournaments.schedule('t1', null);
      expect(bodyOf(sent), {'p_t': 't1', 'p_at': null});
    });
  });

  group('seasons', () {
    test('reads past seasons, with or without a reward', () async {
      final past = (await SupabaseSeasonsRepository(
        answering([
          {
            'season': '2026-11',
            'players': 9,
            'top': [
              {'place': 1, 'user_id': 'u2', 'name': 'Sara', 'points': 900},
            ],
            'mine': {
              'place': 4,
              'points': 310,
              'tier': 'silver',
              'games': 12,
              'wins': 6,
              'coins': 200,
              'gems': 5,
            },
            'me': null,
          },
          {
            'season': '2026-10',
            'players': 3,
            'top': <Object?>[],
            'mine': null,
            'me': {'points': 20, 'games': 1, 'wins': 0, 'tier': 'bronze'},
          },
        ]),
      ).history().load()).value;
      expect(past.first.podium.single.tier, isNull);
      expect(past.first.mine?.reward, const Money(coins: 200, gems: 5));
      expect(past.last.mine?.place, isNull);
      expect(past.last.mine?.season, '2026-10');
    });

    test('asks for a leaderboard among friends', () async {
      final table =
          (await SupabaseSeasonsRepository(
                    answering([
                      {
                        'user_id': 'u1',
                        'name': 'a',
                        'games': 1,
                        'wins': 1,
                        'best': 12,
                        'avg_score': 12.5,
                        'points': 12,
                        'last_played': _at,
                        'is_me': true,
                      },
                    ]),
                  )
                  .leaderboard(GameKind.carrom, scope: LeaderboardScope.friends)
                  .load())
              .value;
      expect(bodyOf(sent), {'p_game': 'carrom', 'p_scope': 'friends'});
      expect(table.single.average, 12.5);
    });
  });
}
