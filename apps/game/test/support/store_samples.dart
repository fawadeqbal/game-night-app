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
