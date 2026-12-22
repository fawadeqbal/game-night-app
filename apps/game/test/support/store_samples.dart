import 'package:gn_domain/gn_domain.dart';

/// Some of what the shop asks.
final samplePrices = PriceList(
  looks: {
    const LookId('dice', 'ruby'): const LookPrice(
      retired: false,
      coins: 150,
      level: 3,
    ),
    const LookId('dice', 'ocean'): const LookPrice(retired: false, coins: 150),
    const LookId('dice', 'gold'): const LookPrice(
      retired: false,
      coins: 800,
      gems: 40,
    ),
    const LookId('dice', 'galaxy'): const LookPrice(retired: false, gems: 60),
    const LookId('dice', 'lava'): const LookPrice(retired: true, coins: 900),
    const LookId('theme', 'emerald'): const LookPrice(
      retired: false,
      coins: 300,
    ),
    const LookId('frame', 'silver'): const LookPrice(
      retired: false,
      coins: 200,
    ),
    const LookId('frame', 'fire'): const LookPrice(retired: false, gems: 50),
    const LookId('stickers', 'party'): const LookPrice(
      retired: false,
      coins: 250,
    ),
  },
  items: const {
    'boost': (coins: 120, gems: null),
    'reroll': (coins: 40, gems: null),
    'freeze': (coins: 200, gems: 10),
    'dice_reroll': (coins: null, gems: 5),
  },
  dailyCoins: const [20, 30, 40, 50, 60, 80, 100],
  daySevenGems: 5,
  coinsPerGame: 5,
  coinsPerWin: 10,
  allChallengesGems: 2,
);

/// A few days of coins and gems, newest first.
final sampleWallet = [
  for (final (id, day, coins, gems, reason) in const [
    (9, 22, 45, 0, 'pot:ABC234'),
    (8, 22, -20, 0, 'stake:ABC234'),
    (7, 22, -150, 0, 'buy:dice:ruby'),
    (6, 21, 30, 2, 'challenge:win2'),
    (5, 21, 300, -10, 'exchange'),
    (4, 21, 0, 5, 'level:4'),
    (3, 20, 200, 30, 'season:2026-11:gold'),
    (2, 20, 100, 0, 'admin:Sorry for the wait'),
    (1, 20, 20, 0, 'something new'),
  ])
    WalletEntry(
      id: id,
      at: DateTime(2026, 12, day, 9, id),
      change: Money(coins: coins, gems: gems),
      balance: const Money(coins: 460, gems: 45),
      reason: reason,
    ),
];

/// A day in the shop.
final sampleStore = Store(
  offers: const [
    StoreOffer(
      id: 'box_lc',
      section: 'boxes',
      title: 'Lucky box',
      icon: '🎁',
      cost: Money(coins: 500),
      reward: Reward(items: {'box_lucky': 1}),
      once: false,
      left: 2,
      tag: '2 a day',
    ),
    StoreOffer(
      id: 'box_l5',
      section: 'boxes',
      title: '5 Lucky boxes',
      icon: '🎁',
      cost: Money(gems: 60),
      reward: Reward(items: {'box_lucky': 5}),
      once: false,
      tag: 'Save 20%',
    ),
    StoreOffer(
      id: 'box_g1',
      section: 'boxes',
      title: 'Golden box',
      icon: '🎁',
      cost: Money(gems: 40),
      reward: Reward(items: {'box_gold': 1}),
      once: false,
    ),
    StoreOffer(
      id: 'box_d1',
      section: 'boxes',
      title: 'Diamond box',
      icon: '🎁',
      cost: Money(gems: 100),
      reward: Reward(items: {'box_diamond': 1}),
      once: false,
      tag: 'Rare looks',
    ),
    StoreOffer(
      id: 'coins_s',
      section: 'coins',
      title: 'Pile of coins',
      icon: '🪙',
      cost: Money(gems: 10),
      reward: Reward(money: Money(coins: 300)),
      once: false,
    ),
    StoreOffer(
      id: 'coins_m',
      section: 'coins',
      title: 'Bag of coins',
      icon: '💰',
      cost: Money(gems: 30),
      reward: Reward(money: Money(coins: 1000)),
      once: false,
      tag: 'Popular',
    ),
    StoreOffer(
      id: 'coins_l',
      section: 'coins',
      title: 'Chest of coins',
      icon: '🧰',
      cost: Money(gems: 100),
      reward: Reward(money: Money(coins: 3600)),
      once: false,
      tag: 'Best value',
    ),
    StoreOffer(
      id: 'gems_s',
      section: 'gems',
      title: 'Handful of gems',
      icon: '💎',
      cost: Money(coins: 600),
      reward: Reward(money: Money(gems: 5)),
      once: false,
      left: 3,
    ),
    StoreOffer(
      id: 'gems_l',
      section: 'gems',
      title: 'Crate of gems',
      icon: '💎',
      cost: Money(coins: 2800),
      reward: Reward(money: Money(gems: 30)),
      once: false,
      left: 0,
      tag: 'Best value',
    ),
    StoreOffer(
      id: 'starter',
      section: 'bundles',
      title: 'Starter pack',
      icon: '🎁',
      cost: Money(gems: 20),
      reward: Reward(
        money: Money(coins: 1500),
        items: {'dice_reroll': 3, 'boost': 1, 'box_gold': 1},
      ),
      once: true,
      left: 1,
      tag: 'One time only',
    ),
    StoreOffer(
      id: 'reroll_1',
      section: 'items',
      title: 'Dice re-roll',
      icon: '🎲',
      cost: Money(gems: 5),
      reward: Reward(items: {'dice_reroll': 1}),
      once: false,
    ),
    StoreOffer(
      id: 'boost_1',
      section: 'items',
      title: 'Coin boost',
      icon: '🚀',
      cost: Money(coins: 150),
      reward: Reward(items: {'boost': 1}),
      once: false,
    ),
  ],
  deals: const [
    StoreDeal(
      look: LookId('dice', 'marble'),
      price: 140,
      was: 200,
      owned: false,
    ),
    StoreDeal(
      look: LookId('theme', 'sunset'),
      price: 140,
      was: 200,
      owned: true,
    ),
  ],
  dealsEnd: DateTime(2026, 12, 22, 21, 59),
  giftCoins: 50,
  giftReadyAt: DateTime(2026, 12, 22, 11),
  rerollGems: 5,
);

const sampleOdds = {
  BoxKind.lucky: [
    BoxOdds(
      prize: 'coins_s',
      percent: 40,
      reward: Reward(money: Money(coins: 100)),
    ),
    BoxOdds(
      prize: 'item',
      percent: 27.5,
      reward: Reward(items: {'dice_reroll': 1}),
    ),
    BoxOdds(prize: 'look', percent: 5, reward: Reward()),
  ],
};
