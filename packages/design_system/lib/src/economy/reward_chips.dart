import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:material_ui/material_ui.dart';

/// `.arw`: what something pays, as a row of small pills.
class RewardChips extends StatelessWidget {
  const RewardChips({
    required this.spokenLabel,
    this.coins = 0,
    this.gems = 0,
    this.items = const [],
    this.look,
    this.isOnDark = false,
    this.isCentered = false,
    super.key,
  });

  /// All of it, read out.
  final String spokenLabel;
  final int coins;
  final int gems;

  /// The emoji of each item, and how many.
  final List<(String, int)> items;

  /// The name of a look.
  final String? look;

  /// On a coloured card (`.bundle .rc`).
  final bool isOnDark;
  final bool isCentered;

  @override
  Widget build(BuildContext context) => Semantics(
    label: spokenLabel,
    excludeSemantics: true,
    child: Wrap(
      alignment: isCentered ? WrapAlignment.center : WrapAlignment.start,
      spacing: 5,
      runSpacing: 5,
      children: [
        if (coins > 0)
          _Chip(
            formatShort(coins),
            icon: const CoinIcon(size: 18),
            fill: isOnDark ? null : _gold,
          ),
        if (gems > 0)
          _Chip(
            formatShort(gems),
            icon: const GemIcon(size: 18),
            fill: isOnDark ? null : _ice,
          ),
        for (final (emoji, count) in items)
          _Chip(
            '×$count',
            icon: Text(
              emoji,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 15),
            ),
            fill: isOnDark ? null : _soft,
          ),
        if (look case final look?) _Chip(look, fill: isOnDark ? null : _soft),
      ],
    ),
  );

  static Color _gold(GameColors c) =>
      Color.alphaBlend(GameColors.gold.withValues(alpha: .28), c.card);
  static Color _ice(GameColors c) =>
      Color.alphaBlend(GameColors.gem.withValues(alpha: .34), c.card);
  static Color _soft(GameColors c) => c.soft;
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, {required this.fill, this.icon});

  final String text;
  final Widget? icon;

  /// Null on a coloured card.
  final Color Function(GameColors c)? fill;

  static const _onDark = Color(0x29FFFFFF);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x8,
        vertical: Space.x2,
      ),
      decoration: BoxDecoration(
        color: fill?.call(c) ?? _onDark,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x4,
        children: [
          ?icon,
          Flexible(
            child: Text(
              text,
              style: GameType.display(
                FontSizes.body,
                letterSpacing: 0,
              ).copyWith(color: fill == null ? GameColors.onFelt : c.ink),
            ),
          ),
        ],
      ),
    );
  }
}
