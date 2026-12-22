import 'package:gn_domain/gn_domain.dart';

/// Two rewards and an activity that wait, and one that was collected.
final sampleStash = Stash(
  waiting: [
    StashItem(
      id: 1,
      at: DateTime(2026, 12, 22, 10),
      source: 'champion:FRIYAY',
      reward: const Reward(
        money: Money(coins: 500, gems: 10),
        items: {'box_gold': 1},
      ),
    ),
    StashItem(
      id: 2,
      at: DateTime(2026, 12, 21, 12),
      source: 'level:5',
      reward: const Reward(money: Money(coins: 150)),
    ),
  ],
  activities: const [
    Activity(
      id: 'm_games_1',
      kind: ActivityKind.milestone,
      title: 'Play 10 games',
      icon: '🎲',
      reward: Reward(money: Money(coins: 100, gems: 2)),
      goal: 10,
      progress: 10,
    ),
  ],
  recent: [
    StashItem(
      id: 3,
      at: DateTime(2026, 12, 20, 12),
      source: 'challenge',
      reward: const Reward(money: Money(coins: 40)),
      claimedAt: DateTime(2026, 12, 20, 13),
    ),
  ],
);
