import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// One in use, and one to buy.
Widget lookTileUseCase(BuildContext context) => OnFelt(
  children: [
    TileGrid(
      columns: isLargeText(context) ? 1 : 2,
      children: [
        LookTile(
          picture: const DicePicture(DiceSkin.ruby),
          name: 'Ruby',
          note: 'Free at level 3',
          onTry: () {},
          tryLabel: 'Try Ruby',
          isInUse: true,
          actions: const [LookState('In use')],
        ),
        LookTile(
          picture: const BoardPicture(Board.ocean),
          name: 'Blue felt',
          note: '',
          onTry: () {},
          tryLabel: 'Try Blue felt',
          actions: [
            ConfirmButton(
              label: '300',
              confirmLabel: 'Tap to buy',
              spokenLabel: 'Buy for 300 coins',
              kind: GameButtonKind.gold,
              icon: const CoinIcon(size: 18),
              onConfirmed: () {},
            ),
          ],
        ),
      ],
    ),
  ],
);

Widget lockedLookTileUseCase(BuildContext context) => OnFelt(
  children: [
    TileGrid(
      columns: isLargeText(context) ? 1 : 2,
      children: [
        LookTile(
          picture: const TitleTag('Winner', isBig: true),
          name: 'Winner',
          note: 'Win 10 games',
          onTry: () {},
          tryLabel: 'Try Winner',
          actions: const [
            LookState.locked(
              'Locked: Win 10 games',
              icon: GameIcon(GameIcons.lock),
            ),
          ],
        ),
        LookTile(
          picture: const EmojiPicture('🎲', count: '×2'),
          name: 'Dice re-roll',
          note: 'Throw again.',
          actions: [
            ConfirmButton(
              label: '5',
              confirmLabel: 'Tap to buy',
              spokenLabel: 'Buy for 5 gems',
              kind: GameButtonKind.gem,
              icon: const GemIcon(size: 18),
              onConfirmed: () {},
            ),
          ],
        ),
      ],
    ),
  ],
);

Widget diceSkinsUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Wrap(
        spacing: Space.x14,
        runSpacing: Space.x14,
        children: [for (final skin in DiceSkin.values) DicePicture(skin)],
      ),
    ),
  ],
);

Widget framesUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Wrap(
        spacing: Space.x18,
        runSpacing: Space.x18,
        children: [
          for (final frame in AvatarFrame.values)
            GameAvatar(
              name: 'Ali',
              color: GameAvatar.colors.first,
              size: 48,
              frame: frame,
            ),
        ],
      ),
    ),
  ],
);

Widget boardPictureUseCase(BuildContext context) => const OnFelt(
  children: [BoardPicture(Board.royal, isBig: true, skin: DiceSkin.gold)],
);

Widget balanceCardUseCase(BuildContext context) => const OnFelt(
  children: [
    TileGrid(
      columns: 2,
      children: [
        BalanceCard.coins(
          amount: '12.4K',
          label: 'Coins',
          spokenLabel: '12400 coins',
        ),
        BalanceCard.gems(amount: '36', label: 'Gems', spokenLabel: '36 gems'),
      ],
    ),
  ],
);

Widget walletRowUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          WalletRow(
            emoji: '💰',
            title: 'Won the pot · ABC234',
            when: '9:09 AM',
            coins: 45,
            spokenAmounts: '+45 coins',
          ),
          WalletRow(
            emoji: '💎',
            title: 'Gems to coins',
            when: '9:05 AM',
            coins: 300,
            gems: -10,
            spokenAmounts: '+300 coins, -10 gems',
          ),
        ],
      ),
    ),
  ],
);

Widget feltHeadingUseCase(BuildContext context) => OnFelt(
  children: [
    FeltHeading(
      'Dice',
      icon: GameIcons.kindDice,
      detail: '2 of 12',
      trailing: FeltPill(
        label: 'More',
        spokenLabel: 'More Dice',
        icon: const GameIcon(GameIcons.kindPlus),
        onPressed: () {},
      ),
    ),
  ],
);
