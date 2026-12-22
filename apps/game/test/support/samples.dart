import 'package:gn_domain/gn_domain.dart';

/// What a player has earned, with only what a test is about.
Progress sampleProgress({
  int coins = 0,
  int gems = 0,
  int level = 1,
  int intoLevel = 0,
  bool claimedToday = false,
  int luckyLeft = 0,
}) => Progress(
  balance: Money(coins: coins, gems: gems),
  xp: (level - 1) * 100 + intoLevel,
  level: level,
  intoLevel: intoLevel,
  streak: 0,
  bestStreak: 0,
  claimedToday: claimedToday,
  luckyLeft: luckyLeft,
  freezesNeeded: 0,
  challenges: const [],
  swapsUsed: 0,
  swapCost: SwapCost.free,
  canTopUp: false,
  boostGames: 0,
  owned: const {},
  items: const {},
  equipped: const {},
  today: DateTime(2026, 12, 22),
);
