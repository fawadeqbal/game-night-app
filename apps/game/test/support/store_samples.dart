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
