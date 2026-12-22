import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

Widget _price(String price, {required bool isGems}) => ConfirmButton(
  label: price,
  confirmLabel: 'Tap to buy',
  spokenLabel: 'Buy for $price ${isGems ? 'gems' : 'coins'}',
  kind: isGems ? GameButtonKind.gem : GameButtonKind.gold,
  icon: isGems ? const GemIcon(size: 18) : const CoinIcon(size: 18),
  onConfirmed: () {},
);

Widget boxTileUseCase(BuildContext context) => OnFelt(
  children: [
    TileGrid(
      columns: isLargeText(context) ? 1 : 3,
      children: [
        for (final kind in GiftBoxKind.values.take(
          isLargeText(context) ? 1 : 3,
        ))
          BoxTile(
            kind: kind,
            name: 'Box',
            count: '×2',
            insideLabel: 'Inside',
            insideSpoken: 'What is inside',
            onInside: () {},
            action: GameButton(
              label: 'Open',
              kind: GameButtonKind.gold,
              isTight: true,
              fullWidth: true,
              onPressed: () {},
            ),
          ),
      ],
    ),
  ],
);

Widget offerRowUseCase(BuildContext context) => OnFelt(
  children: [
    OfferRow(
      look: OfferLook.gold,
      emoji: '🎁',
      title: 'Free gift',
      detail: '50 coins, free every few hours',
      action: GameButton(
        label: 'Claim',
        kind: GameButtonKind.primary,
        fullWidth: true,
        onPressed: () {},
      ),
    ),
    Tagged(
      tag: 'One time only',
      alignment: AlignmentDirectional.topStart,
      child: OfferRow(
        look: OfferLook.hero,
        emoji: '👑',
        title: 'Starter pack',
        action: _price('20', isGems: true),
        child: const RewardChips(
          spokenLabel: '1500 coins, 3 re-rolls',
          coins: 1500,
          items: [('🎲', 3)],
          isOnDark: true,
        ),
      ),
    ),
    OfferRow(
      emoji: '🚀',
      count: '×2',
      title: 'Coin boost',
      detail: 'Your next 3 games pay double.',
      action: _price('150', isGems: false),
    ),
  ],
);

Widget rewardChipsUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: RewardChips(
        spokenLabel: '150 coins, 3 gems, 2 boosts, Gold',
        coins: 150,
        gems: 3,
        items: [('🚀', 2)],
        look: 'Gold',
      ),
    ),
  ],
);

Widget oddsRowUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: Column(
        spacing: Space.x6,
        children: [
          OddsRow(
            prize: RewardChips(spokenLabel: '100 coins', coins: 100),
            chance: '40%',
          ),
          OddsRow(prize: RowWords('A look you do not own'), chance: '5%'),
        ],
      ),
    ),
  ],
);
