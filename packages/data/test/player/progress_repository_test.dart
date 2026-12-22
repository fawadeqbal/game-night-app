import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

/// What the server answers for a new player with one swap used.
const _progress = {
  'xp': 150,
  'gems': 5,
  'into': 50,
  'coins': 25,
  'items': {'freeze': 2},
  'level': 2,
  'lucky': null,
  'today': '2026-12-22',
  'topup': true,
  'streak': 3,
  'equipped': {'dice': 'gold', 'frame': 'none'},
  'next_day': 4,
  'unlocked': ['dice:classic', 'dice:gold'],
  'swap_cost': 'gems',
  'challenges': [
    {
      'id': 'ladders3',
      'xp': 40,
      'done': false,
      'goal': 3,
      'coins': 20,
      'progress': 1,
    },
  ],
  'lucky_left': 3,
  'swaps_used': 1,
  'best_streak': 9,
  'boost_games': 0,
  // Null, not false, before the first claim ever.
  'claimed_today': null,
  'freeze_needed': 1,
};

void main() {
  late http.Request sent;

  SupabaseProgressRepository answering(Object? answer) =>
      SupabaseProgressRepository(
        fakeBackend((request) async {
          sent = request;
          return json(request, answer);
        }),
      );

  test('reads a play of the Lucky dice, open and cashed in', () async {
    const open = {
      'id': 'p1',
      'dice': [1, 2, 3],
      'rerolls': 2,
      'done': false,
      'prize': null,
      'preview': {'kind': 'straight', 'coins': 60, 'gems': 0, 'item': true},
      'plays_left': 2,
    };
    final play = (await answering(open).rollLucky('p1', {0, 2})).value;
    expect(play.hand, LuckyHand.straight);
    expect(play.reward, const Reward(money: Money(coins: 60)));
    expect(sent.body, contains('[true,false,true]'));

    final done = await answering({
      ...open,
      'done': true,
      'prize': {'kind': 'straight', 'coins': 60, 'gems': 0, 'item': 'boost'},
    }).cashLucky('p1');
    expect(done.value.reward.items, {'boost': 1});
  });

  test('reads everything the player has earned', () async {
    final progress = (await answering(_progress).mine().load()).value;
    expect(progress.balance, const Money(coins: 25, gems: 5));
    expect(progress.claimedToday, isFalse);
    expect(progress.nextRewardDay, 4);
    expect(progress.swapCost, SwapCost.gems);
    expect(progress.owns('dice', 'gold'), isTrue);
    expect(progress.owns('dice', 'ruby'), isFalse);
    expect(progress.items, {'freeze': 2});
    expect(progress.challenges.single.goal, 3);
    expect(progress.today, DateTime.utc(2026, 12, 22));
  });

  test('swaps a challenge', () async {
    final swapped = await answering(_progress).swapChallenge('chain1');
    expect(swapped.isOk, isTrue);
    expect(bodyOf(sent), {'p_cid': 'chain1'});
  });

  test('reads the wallet and asks for the page after the last', () async {
    final wallet = await answering([
      {
        'id': 7,
        'at': '2026-12-21T23:00:46.889806+00:00',
        'why': 'level:2',
        'gems': 5,
        'coins': -100,
        'gems_after': 5,
        'coins_after': 25,
      },
    ]).wallet(before: 8);
    expect(bodyOf(sent), {'p_before': 8});
    final entry = wallet.value.single;
    expect(entry.change, const Money(coins: -100, gems: 5));
    expect(entry.balance, const Money(coins: 25, gems: 5));
    expect(entry.reason, 'level:2');
  });

  test("the server's clock is used, and read again after a while", () async {
    final device = FixedClock(DateTime.utc(2026, 12, 22, 3));
    var reads = 0;
    final clock = ServerClock(
      fakeBackend((request) async {
        reads++;
        // The round trip takes 2 seconds, and the phone is an hour behind.
        device.advance(const Duration(seconds: 2));
        return json(request, '2026-12-22T04:00:01+00:00');
      }),
      device: device,
    );
    await clock.sync();
    expect(clock.now(), DateTime.utc(2026, 12, 22, 4, 0, 2));

    await clock.sync();
    expect(reads, 1);
    device.advance(const Duration(minutes: 6));
    await clock.sync();
    expect(reads, 2);
  });
}
