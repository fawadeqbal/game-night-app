import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.whist li`: coins or gems that came in or went out, on a card.
class WalletRow extends StatelessWidget {
  const WalletRow({
    required this.emoji,
    required this.title,
    required this.when,
    required this.spokenAmounts,
    this.coins = 0,
    this.gems = 0,
    super.key,
  });

  final String emoji;

  /// Why.
  final String title;
  final String when;

  /// Below 0 for what went out.
  final int coins;
  final int gems;

  /// Read out for [coins] and [gems], such as "minus 50 coins".
  final String spokenAmounts;

  static const double _picture = 38;
  static const double _radius = 12;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GameType.body(
            FontSizes.body,
            weight: GameFonts.bold,
          ).copyWith(color: c.ink),
        ),
        Text(
          when,
          style: GameType.body(
            FontSizes.label,
            weight: GameFonts.extraBold,
          ).copyWith(color: c.muted),
        ),
      ],
    );
    final amounts = Semantics(
      label: spokenAmounts,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (coins != 0) _Amount(coins, const CoinIcon(size: 16)),
          if (gems != 0) _Amount(gems, const GemIcon(size: 16)),
        ],
      ),
    );
    return MergeSemantics(
      child: Row(
        spacing: Space.x10,
        children: [
          ExcludeSemantics(
            child: Container(
              width: _picture,
              height: _picture,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.soft,
                borderRadius: BorderRadius.circular(_radius),
              ),
              child: Text(
                emoji,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          if (isLargeText(context))
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [words, amounts],
              ),
            )
          else ...[
            Expanded(child: words),
            amounts,
          ],
        ],
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount(this.amount, this.icon);

  final int amount;
  final Widget icon;

  static const _up = (Color(0xFF11734A), Color(0xFF5EE6A0));
  static const _down = (Color(0xFF9A2416), Color(0xFFFF9A8A));

  @override
  Widget build(BuildContext context) {
    final (light, dark) = amount > 0 ? _up : _down;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      spacing: 3,
      children: [
        Text(
          '${amount > 0 ? '+' : '−'}${amount.abs()}',
          style: GameType.display(
            FontSizes.h3,
            letterSpacing: 0,
          ).copyWith(color: isDark ? dark : light),
        ),
        icon,
      ],
    );
  }
}
