import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

const _end = '2026-12-22T19:00:00+00:00';

const _progress = {
  'coins': 5520,
  'gems': 176,
  'xp': 60,
  'into': 60,
  'level': 1,
  'items': {'freeze': 1},
  'today': '2026-12-22',
  'topup': false,
  'streak': 1,
  'equipped': {'dice': 'classic'},
  'next_day': null,
  'unlocked': <String>[],
  'swap_cost': 'free',
  'challenges': <Object?>[],
  'claimed_today': true,
};

void main() {
  late http.Request sent;

  Backend answering(Object? answer) => fakeBackend((request) async {
    sent = request;
    return json(request, answer);
  });

  group('store', () {
    test('reads offers, deals and the gift', () async {
      final result = await SupabaseStoreRepository(
        answering({
          'gift': {'coins': 50, 'ready_at': _end},
          'deals': [
            {
              'id': 'wood',
              'was': 350,
              'kind': 'dice',
              'owned': false,
              'price': 245,
            },
          ],
          'offers': [
            {
              'id': 'starter',
              'qty': 0,
              'tag': 'One time only',
              'gems': 0,
              'icon': '🎁',
              'item': null,
              'left': 1,
              'once': true,
              'sect': 'bundles',
              'coins': 1500,
              'items': {'boost': 1, 'box_gold': 1},
              'title': 'Starter pack',
              'per_day': null,
              'cost_gems': 20,
              'cost_coins': 0,
            },
          ],
          'deals_end': _end,
          'reroll_gems': 5,
        }),
      ).store().load();
      final store = result.value;
      expect(store.offers.single.cost, const Money(gems: 20));
      expect(
        store.offers.single.reward,
        const Reward(
          money: Money(coins: 1500),
          items: {'boost': 1, 'box_gold': 1},
        ),
      );
      expect(store.deals.single.look, const LookId('dice', 'wood'));
      expect(store.dealsEnd, DateTime.utc(2026, 12, 22, 19));
    });

    test('names a deal the way the server does', () async {
      final bought = await SupabaseStoreRepository(answering(_progress))
          .buyDeal(const LookId('dice', 'wood'));
      expect(bodyOf(sent), {'p_offer': 'deal:dice:wood'});
      expect(bought.value.balance.coins, 5520);
    });

    test('buys a look with coins or gems', () async {
      final store = SupabaseStoreRepository(answering(_progress));
      await store.buyLook(const LookId('dice', 'ruby'));
      expect(sent.url.pathSegments.last, 'shop_buy');
      await store.buyLook(const LookId('dice', 'ruby'), withGems: true);
      expect(sent.url.pathSegments.last, 'shop_buy_gems');
      expect(bodyOf(sent), {'p_kind': 'dice', 'p_id': 'ruby'});
    });

    test('opens a box with an item, and one with a look', () async {
      Future<Reward> open(Map<String, Object?> prize) async =>
          (await SupabaseStoreRepository(
            answering({
              'box': 'box_lucky',
              'prize': prize,
              'progress': _progress,
            }),
          ).openBox(BoxKind.lucky)).value.reward;

      expect(
        await open({'prize': 'freeze', 'item': 'freeze', 'qty': 1}),
        const Reward(items: {'freeze': 1}),
      );
      expect(
        await open({'prize': 'look', 'kind': 'theme', 'id': 'ocean'}),
        const Reward(look: LookId('theme', 'ocean')),
      );
    });

    test('knows what can be bought with what', () async {
      final prices = (await SupabaseStoreRepository(
        answering({
          'daily': [20, 25, 30, 35, 40, 50, 150],
          'items': {
            'freeze': {'gems': 10, 'coins': null},
          },
          'looks': [
            {
              'id': 'ruby',
              'lvl': 3,
              'off': false,
              'gems': null,
              'kind': 'dice',
              'price': 150,
            },
          ],
          'day7Gems': 5,
          'gameCoins': 10,
          'winCoins': 15,
          'allChallengesGems': 3,
        }),
      ).prices().load()).value;
      expect(prices.looks[const LookId('dice', 'ruby')]?.coins, 150);
      expect(prices.items['freeze'], (coins: null, gems: 10));
      expect(prices.dailyCoins.last, 150);
    });
  });

  group('rewards', () {
    test('counts finished activities as waiting', () async {
      final stash = (await SupabaseRewardsRepository(
        answering({
          'pending': [
            {
              'id': 4,
              'at': _end,
              'source': 'champion:ABC123',
              'coins': 700,
              'gems': 0,
              'item': null,
              'qty': 0,
            },
          ],
          'ready': [
            {
              'id': 'd_win1',
              'qty': 0,
              'gems': 1,
              'icon': '🏆',
              'item': null,
              'kind': 'daily',
              'tier': 1,
              'coins': 50,
              'title': 'Win a game',
            },
            {'id': 'x', 'kind': 'hourly'},
          ],
          'recent': <Object?>[],
        }),
      ).stash().load()).value;
      expect(stash.count, 2);
      expect(stash.waiting.single.reward.money.coins, 700);
      expect(stash.activities.single.isReady, isTrue);
    });

    test('collecting says what was given', () async {
      final got = await SupabaseRewardsRepository(
        answering({'id': 4, 'coins': 0, 'gems': 5, 'item': 'boost', 'qty': 2}),
      ).collect(4);
      expect(bodyOf(sent), {'p_id': 4});
      expect(
        got.value,
        const Reward(money: Money(gems: 5), items: {'boost': 2}),
      );
    });

    test('reads the calendar with its rare looks', () async {
      final calendar = (await SupabaseRewardsRepository(
        answering({
          'month': '2026-12',
          'today': 22,
          'claims': 1,
          'claimedToday': true,
          'daysInMonth': 31,
          'days': [
            {
              'day': 31,
              'qty': 0,
              'gems': 0,
              'item': null,
              'look': 'dice:galaxy',
              'rare': true,
              'coins': 0,
              'owned': true,
              'dupeGems': 40,
            },
          ],
        }),
      ).calendar().load()).value;
      final day = calendar.days.single;
      expect(day.reward.look, const LookId('dice', 'galaxy'));
      expect(day.owned, isTrue);
      expect(day.gemsIfOwned, 40);
    });

    test('gives each side of an invite step its own reward', () async {
      final invites = (await SupabaseRewardsRepository(
        answering({
          'max': 100,
          'code': 'C9QAAP',
          'guest': false,
          'steps': [
            {
              'sort': 1,
              'step': 'join',
              'title': 'Joins with your code',
              'invitee_box': 'box_lucky',
              'inviter_box': null,
              'invitee_gems': 10,
              'inviter_gems': 0,
              'invitee_coins': 500,
              'inviter_coins': 200,
            },
          ],
          'joined': 0,
          'friends': <Object?>[],
          'qualified': 0,
          'can_redeem': true,
          'invited_by': null,
          'redeem_until': _end,
        }),
      ).invites().load()).value;
      final step = invites.steps.single;
      expect(step.forInviter, const Reward(money: Money(coins: 200)));
      expect(
        step.forFriend,
        const Reward(
          money: Money(coins: 500, gems: 10),
          items: {'box_lucky': 1},
        ),
      );
    });
  });

  test('config: features, games and table colours', () async {
    final config = (await SupabaseConfigRepository(
      answering({
        'maintenance': null,
        'features': {'chat': true, 'clubs': false},
        'announcements': <Object?>[],
        'text': {
          'en': {'home.title': 'Hello'},
          'ur': <String, Object?>{},
        },
        'games': {
          'carrom': {
            'free': false,
            'modes': {'cpu': true, 'room': true, 'ranked': false},
            'quick': {'to': 0, 'timer': 20, 'players': 2},
            'tfees': [25, 50],
            'tfree': true,
            'ranked': {'to': 0, 'timer': 20, 'players': 2},
            'tables': [50, 100],
            'tsplit': 70,
          },
          'chess': <String, Object?>{},
        },
        'newGames': {
          'ludo': {
            'free': false,
            'modes': {'cpu': true, 'room': true, 'quick': true},
            'quick': {'teams': false, 'pieces': 2, 'timer': 20},
            'tfees': <int>[],
            'tfree': false,
            'ranked': {'teams': false, 'pieces': 2, 'timer': 20},
            'tables': [100],
            'tsplit': 70,
          },
        },
        'looks': [
          {
            'c1': '#4cc27a',
            'c2': '#1d7444',
            'icon': '☕',
            'name': 'Garden Café',
            'coins': 50,
            'tagline': 'Easy start, quick wins',
          },
        ],
      }),
    ).current().load()).value;
    expect(config.has('chat'), isTrue);
    expect(config.has('clubs'), isFalse);
    expect(config.has('something new'), isTrue);
    expect(config.games.keys, [GameKind.carrom, GameKind.ludo]);
    expect(
      config.games[GameKind.ludo]?.quickRules,
      const GameRules.ludo(pieces: 2, timer: 20),
    );
    expect(config.games[GameKind.carrom]?.modes, {PlayMode.cpu, PlayMode.room});
    expect(config.tables.single.light, 0xFF4CC27A);
    expect(config.text['en'], {'home.title': 'Hello'});
  });
}
