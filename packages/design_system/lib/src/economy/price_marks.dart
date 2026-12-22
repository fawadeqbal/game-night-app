import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:material_ui/material_ui.dart';

/// `.deal .was`: the price before.
class WasPrice extends StatelessWidget {
  const WasPrice(this.coins, {required this.spokenLabel, super.key});

  final int coins;
  final String spokenLabel;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      label: spokenLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Space.x2,
        children: [
          const CoinIcon(size: 14),
          Text(
            '$coins',
            style: GameType.body(FontSizes.small, weight: GameFonts.extraBold)
                .copyWith(
                  color: c.muted,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: c.muted,
                ),
          ),
        ],
      ),
    );
  }
}

/// `.pack .pki`, `.pamt`: a pile of coins or gems, and how many.
class PilePicture extends StatelessWidget {
  const PilePicture(this.emoji, {this.coins = 0, this.gems = 0, super.key});

  final String emoji;
  final int coins;
  final int gems;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      spacing: Space.x2,
      children: [
        Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: const TextStyle(fontSize: 34, height: 1.1),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.x4,
          children: [
            if (gems > 0) const GemIcon(size: 20) else const CoinIcon(size: 20),
            Text(
              formatFull(gems > 0 ? gems : coins),
              textScaler: TextScaler.noScaling,
              style: GameType.display(
                FontSizes.titleL,
                letterSpacing: 0,
              ).copyWith(color: GameColors.of(context).ink),
            ),
          ],
        ),
      ],
    ),
  );
}

/// `.odds li`: what can come out of a box, and how often.
class OddsRow extends StatelessWidget {
  const OddsRow({required this.prize, required this.chance, super.key});

  final Widget prize;
  final String chance;

  static const double _radius = 12;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.x12, vertical: 9),
        decoration: BoxDecoration(
          color: c.soft,
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: Row(
          spacing: Space.x10,
          children: [
            Expanded(child: prize),
            RowWords(chance),
          ],
        ),
      ),
    );
  }
}

/// The words of an [OddsRow].
class RowWords extends StatelessWidget {
  const RowWords(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GameType.body(
      FontSizes.body,
      weight: GameFonts.black,
    ).copyWith(color: GameColors.of(context).ink),
  );
}
