import 'package:gn_domain/src/economy/reward.dart';
import 'package:gn_domain/src/progress/progress.dart';

extension RewardTotal on Iterable<Reward> {
  /// All of them as one. Looks are left out: there is only room for one.
  Reward get total {
    var coins = 0;
    var gems = 0;
    final items = <String, int>{};
    for (final reward in this) {
      coins += reward.money.coins;
      gems += reward.money.gems;
      reward.items.forEach((id, count) => items[id] = (items[id] ?? 0) + count);
    }
    return Reward(
      money: Money(coins: coins, gems: gems),
      items: items,
    );
  }
}
