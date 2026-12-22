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

/// Missions of each kind: one ready, one under way, one taken.
final sampleActivities = Activities(
  dayEnds: DateTime(2026, 12, 23),
  weekEnds: DateTime(2026, 12, 27, 14),
  all: const [
    Activity(
      id: 'd_win1',
      kind: ActivityKind.daily,
      title: 'Win a game',
      icon: '🏆',
      reward: Reward(money: Money(coins: 50, gems: 1)),
      metric: 'wins',
    ),
    Activity(
      id: 'd_play2',
      kind: ActivityKind.daily,
      title: 'Play 2 games with friends',
      icon: '🎲',
      reward: Reward(money: Money(coins: 40)),
      goal: 2,
      metric: 'games',
    ),
    Activity(
      id: 'd_dsix',
      kind: ActivityKind.daily,
      title: 'Roll a double six',
      icon: '🎯',
      reward: Reward(money: Money(coins: 30)),
      claimed: true,
      metric: 'dsix',
    ),
    Activity(
      id: 'w_play15',
      kind: ActivityKind.weekly,
      title: 'Play 15 games',
      icon: '🎲',
      reward: Reward(
        money: Money(coins: 150, gems: 3),
        items: {'box_lucky': 1},
      ),
      goal: 15,
      progress: 9,
      metric: 'games',
    ),
    Activity(
      id: 'm_games_2',
      kind: ActivityKind.milestone,
      title: 'Play 50 games',
      icon: '🎲',
      reward: Reward(money: Money(coins: 300, gems: 5)),
      tier: 2,
      goal: 50,
      progress: 50,
      metric: 'games',
    ),
    Activity(
      id: 'm_games_1',
      kind: ActivityKind.milestone,
      title: 'Play 10 games',
      icon: '🎲',
      reward: Reward(money: Money(coins: 100, gems: 2)),
      goal: 10,
      progress: 50,
      claimed: true,
      metric: 'games',
    ),
    Activity(
      id: 'm_friends_1',
      kind: ActivityKind.milestone,
      title: 'Make a friend',
      icon: '🤝',
      reward: Reward(money: Money(coins: 50, gems: 1)),
      claimed: true,
      metric: 'friends',
    ),
  ],
);

/// Twelve of this month's days, eight of them taken.
final sampleCalendar = RewardCalendar(
  month: '2026-12',
  today: 22,
  claims: 8,
  claimedToday: false,
  days: [
    for (var day = 1; day <= 31; day++)
      CalendarDay(
        day: day,
        reward: day == 14
            ? const Reward(look: LookId('frame', 'silver'))
            : day == 28
            ? const Reward(items: {'box_gold': 1})
            : Reward(
                money: day.isEven
                    ? Money(gems: 1 + day ~/ 7)
                    : Money(coins: 20 + day * 5),
              ),
        rare: day == 14 || day == 28,
        gemsIfOwned: day == 14 ? 15 : 0,
        owned: day == 14,
      ),
  ],
);

/// Today's three challenges, one of them done.
const sampleChallenges = [
  DailyChallenge(
    id: 'play3',
    goal: 3,
    progress: 1,
    xp: 40,
    coins: 20,
    done: false,
  ),
  DailyChallenge(
    id: 'dsix2',
    goal: 2,
    progress: 2,
    xp: 50,
    coins: 20,
    done: true,
  ),
  DailyChallenge(
    id: 'chain1',
    goal: 1,
    progress: 0,
    xp: 60,
    coins: 30,
    done: false,
  ),
];

/// Someone new, with one friend who joined and one who plays a lot.
final sampleInvites = Invites(
  code: 'ALI234',
  isGuest: false,
  canRedeem: true,
  redeemUntil: DateTime(2026, 12, 29),
  joined: 2,
  qualified: 1,
  most: 25,
  steps: const [
    InviteStep(
      id: 'join',
      title: 'Your friend joins with your code',
      forInviter: Reward(money: Money(coins: 100)),
      forFriend: Reward(
        money: Money(coins: 500, gems: 10),
        items: {'box_lucky': 1},
      ),
    ),
    InviteStep(
      id: 'play',
      title: 'Your friend plays 3 games',
      forInviter: Reward(
        money: Money(coins: 300, gems: 10),
        items: {'box_lucky': 1},
      ),
      forFriend: Reward(money: Money(coins: 200)),
    ),
    InviteStep(
      id: 'level',
      title: 'Your friend reaches level 5',
      forInviter: Reward(money: Money(coins: 500, gems: 20)),
      forFriend: Reward(money: Money(coins: 300, gems: 5)),
    ),
  ],
  friends: [
    InvitedFriend(
      userId: 'omar',
      name: 'Omar',
      at: DateTime(2026, 12, 21),
      games: 1,
      level: 2,
      played: false,
      leveledUp: false,
    ),
    InvitedFriend(
      userId: 'sara',
      name: 'Sara',
      at: DateTime(2026, 12, 18),
      games: 3,
      level: 7,
      played: true,
      leveledUp: true,
    ),
  ],
);

/// The rewards for inviting one friend, and then three.
final sampleInviteActivities = Activities(
  dayEnds: DateTime(2026, 12, 23),
  weekEnds: DateTime(2026, 12, 27, 14),
  all: const [
    Activity(
      id: 'm_refer_1',
      kind: ActivityKind.milestone,
      title: 'Bring in a friend',
      icon: '💌',
      reward: Reward(money: Money(coins: 200)),
      progress: 1,
      metric: 'referrals',
    ),
    Activity(
      id: 'm_refer_2',
      kind: ActivityKind.milestone,
      title: 'Bring in 3 friends',
      icon: '💌',
      reward: Reward(money: Money(coins: 500, gems: 10)),
      goal: 3,
      progress: 1,
      tier: 2,
      metric: 'referrals',
    ),
  ],
);
