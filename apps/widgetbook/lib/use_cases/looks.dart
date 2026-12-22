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
