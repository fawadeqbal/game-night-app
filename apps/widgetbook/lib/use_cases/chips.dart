import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// Coins and gems, small and shortened amounts.
Widget amountChipsUseCase(BuildContext context) => OnFelt(
  children: [
    for (final kind in AmountChipKind.values)
      Wrap(
        spacing: Space.x12,
        runSpacing: Space.x12,
        alignment: WrapAlignment.center,
        children: [
          for (final amount in [0, 1250, 2500000])
            AmountChip(amount: amount, kind: kind),
        ],
      ),
  ],
);

/// The level bar, empty to full, plain and gold.
Widget xpBarsUseCase(BuildContext context) => OnFelt(
  children: [
    for (final gold in [false, true])
      for (final progress in [0.0, .4, 1.0])
        XpBar(progress: progress, gold: gold),
  ],
);

/// Avatars in every seat colour, one with a ring, and the badges.
Widget avatarsUseCase(BuildContext context) => OnFelt(
  children: [
    Wrap(
      spacing: Space.x8,
      runSpacing: Space.x8,
      children: [
        for (final color in GameAvatar.colors)
          GameAvatar(name: 'Sara', color: color),
      ],
    ),
    Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x16,
      children: [
        GameAvatar(
          name: 'Fawad',
          color: GameAvatar.colors.first,
          size: 48,
          ring: const AvatarRing(GameColors.gold, 3),
        ),
        const CountBadge(count: 3),
        const CountBadge(count: 120),
        const RedDot(),
      ],
    ),
  ],
);
