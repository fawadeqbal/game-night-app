import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// A friend, with what they own and the wins against each other.
Widget profileHeadUseCase(BuildContext context) => OnFelt(
  children: [
    ProfileHead(
      avatar: GameAvatar(
        name: 'Ali',
        color: GameAvatar.colors.first,
        size: ProfileHead.avatarSize,
        ring: ProfileHead.ring,
      ),
      name: 'Ali',
      onPhoto: (label: 'Change photo', onPressed: () {}),
      onName: (label: 'Change name', onPressed: () {}),
      tags: const [
        HeadTag('Level 25', icon: GameIcons.star),
        HeadTag('DICE', emoji: '🛡️'),
      ],
      detail: 'Last played Dec 18, 2026',
      wealth: const [
        WealthCell(
          icon: CoinIcon(size: 26),
          value: '12.5K',
          label: 'Coins',
          isGold: true,
        ),
        WealthCell(icon: GemIcon(size: 26), value: '36', label: 'Gems'),
      ],
      children: const [
        StandingPill('Friend', icon: GameIcons.resultCheck, isGood: true),
      ],
    ),
  ],
);

Widget headToHeadBarUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: HeadToHeadBar(
        title: 'You vs Sara',
        detail: '7 games together',
        mine: 4,
        theirs: 3,
        spokenLabel: 'You won 4, Sara won 3',
      ),
    ),
  ],
);

Widget profileTilesUseCase(BuildContext context) => OnFelt(
  children: [
    TileGrid(
      children: [
        FigureTile(value: '31', label: 'Games', onPressed: () {}),
        FigureTile(
          value: '14',
          label: 'Wins',
          tone: TileTone.gold,
          onPressed: () {},
        ),
        const FigureTile(
          value: '45%',
          label: 'Win rate',
          tone: TileTone.accent,
        ),
        ShortcutTile(
          icon: const GameIcon(GameIcons.gift),
          title: 'Daily',
          detail: 'Rewards',
          onPressed: () {},
        ),
      ],
    ),
  ],
);

Widget trophiesUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          TileGrid(
            children: [
              TrophyTile(
                metal: TrophyMetal.gold,
                emoji: '🏆',
                count: 1,
                label: 'Champion',
                onPressed: () {},
              ),
              TrophyTile(
                metal: TrophyMetal.silver,
                emoji: '🥈',
                count: 0,
                label: 'Runner-up',
                onPressed: () {},
              ),
            ],
          ),
          TrophyRow(
            emoji: '🏆',
            title: 'Winter cup',
            detail: 'Champion · 8 players',
            onPressed: () {},
          ),
        ],
      ),
    ),
  ],
);

Widget badgeTileUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: TileGrid(
        columns: 2,
        children: [
          BadgeTile(
            emoji: '🎲',
            name: 'First win',
            description: 'Win a game against friends',
            isWon: true,
            progress: 1,
            progressLabel: '1 of 1',
            spokenLabel: 'First win, unlocked',
            onPressed: () {},
          ),
          BadgeTile(
            emoji: '👑',
            name: 'Dice royalty',
            description: 'Win 50 games',
            isWon: false,
            progress: .28,
            progressLabel: '14 of 50',
            spokenLabel: 'Dice royalty, 14 of 50',
            onPressed: () {},
          ),
        ],
      ),
    ),
  ],
);
