import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

Widget _reward(int coins, [int gems = 0]) => CoinText(
  '${CoinText.amount(coins)}${gems > 0 ? ' + ${CoinText.gems(gems)}' : ''}',
);

Widget rankCardUseCase(BuildContext context) => OnFelt(
  children: [
    RankCard(
      look: TierLook.silver,
      tier: 'Silver',
      season: 'December 2026 season',
      timeLeft: const SoftPill('9 days left'),
      points: '460 points · #9 of 41',
      progress: .4,
      next: '240 points to Gold',
      reward: _reward(250),
    ),
  ],
);

Widget tiersUseCase(BuildContext context) => OnFelt(
  children: [
    const Wrap(
      spacing: Space.x8,
      children: [
        TierChip(TierLook.bronze, 'Bronze'),
        TierChip(TierLook.silver, 'Silver'),
        TierChip(TierLook.gold, 'Gold'),
        TierChip(TierLook.diamond, 'Diamond'),
      ],
    ),
    NavCard(
      icon: GameIcons.podium,
      title: 'Season standings',
      detail: 'See who leads this month',
      onPressed: () {},
    ),
  ],
);

Widget seasonUseCase(BuildContext context) => OnFelt(
  children: [
    SeasonCard(
      look: TierLook.gold,
      tier: 'Gold',
      season: 'December 2026',
      timeLeft: const SoftPill('9 days left'),
      standing: '815 points · #2 of 41',
      note: 'Only ranked games count.',
      action: GameButton(
        label: 'Play ranked',
        kind: GameButtonKind.gold,
        compact: true,
        onPressed: () {},
      ),
    ),
  ],
);

Widget standingsUseCase(BuildContext context) => OnFelt(
  children: [
    ScrollPills(
      options: const {
        0: 'Dec', 1: 'Nov', 2: 'Oct', 3: 'Sep', 4: 'Aug', 5: 'Jul', //
      },
      value: 1,
      onChanged: (_) {},
    ),
    StandingRow(
      place: 1,
      avatar: GameAvatar(name: 'Sara', color: GameAvatar.colors[2]),
      name: 'Sara',
      note: '11 wins in 14',
      points: '1240',
      tag: const TierChip(TierLook.diamond, 'Diamond'),
      isFinal: true,
    ),
    const StandingGap(),
    StandingRow(
      place: 9,
      avatar: GameAvatar(name: 'Ali', color: GameAvatar.colors.first),
      name: 'Ali',
      note: '8 wins in 14',
      points: '320',
      tag: const TierChip(TierLook.silver, 'Silver'),
      isMe: true,
    ),
  ],
);

Widget tierRewardsUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        spacing: Space.x8,
        children: [
          TierReward(
            look: TierLook.gold,
            tier: 'Gold',
            from: 'From 700 points · you are here',
            reward: _reward(500, 5),
            isMine: true,
          ),
          TierReward(
            look: TierLook.bronze,
            tier: 'Bronze',
            from: 'Everyone starts here',
            reward: _reward(100),
          ),
        ],
      ),
    ),
  ],
);

Widget pastSeasonUseCase(BuildContext context) => OnFelt(
  children: [
    PastCard(
      title: 'November 2026',
      detail: '28 players',
      mine: const Text('You finished #4 with 420 points'),
      podium: [
        PodiumLine(
          place: 1,
          avatar: GameAvatar(
            name: 'Sara',
            color: GameAvatar.colors[2],
            size: PodiumLine.avatarSize,
          ),
          name: 'Sara',
          points: '1240',
        ),
      ],
    ),
  ],
);
