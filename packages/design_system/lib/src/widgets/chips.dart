import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/sideways.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Which wallet chip: coins or gems, on the felt or on a light card.
enum AmountChipKind {
  /// `.coins` on the felt: dark see-through pill, white number.
  coins,

  /// `.coins.gems` on the felt.
  gems,

  /// `.coinsl .coins` (shop, rewards): gold pill.
  coinsOnLight,

  /// `.coinsl .gems`: ice-blue pill.
  gemsOnLight,
}

/// A coin or gem balance (`.coins` on the web): icon and a short number.
class AmountChip extends StatelessWidget {
  const AmountChip({
    required this.amount,
    this.kind = AmountChipKind.coins,
    this.isSmall = false,
    this.spokenLabel,
    super.key,
  });

  /// Read out, such as "120 coins". In English when it is left out.
  final String? spokenLabel;

  final int amount;
  final AmountChipKind kind;

  /// In a game's row of chips, which sets its height.
  final bool isSmall;

  static const _onFelt = Color(0x47000000);
  static const _gemFill = Color(0xFFBFF0FF);
  static const _gemInk = Color(0xFF0B3C50);

  @override
  Widget build(BuildContext context) {
    final (fill, ink) = switch (kind) {
      AmountChipKind.coins ||
      AmountChipKind.gems => (_onFelt, GameColors.onFelt),
      AmountChipKind.coinsOnLight => (GameColors.gold, GameColors.goldInk),
      AmountChipKind.gemsOnLight => (_gemFill, _gemInk),
    };
    final gem =
        kind == AmountChipKind.gems || kind == AmountChipKind.gemsOnLight;
    return Semantics(
      label: spokenLabel ?? '$amount ${gem ? 'gems' : 'coins'}',
      excludeSemantics: true,
      child: Container(
        padding: isSmall
            ? const EdgeInsets.fromLTRB(4, 0, 10, 0)
            : const EdgeInsets.fromLTRB(8, 6, 12, 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            if (gem) const GemIcon() else const CoinIcon(),
            Text(
              formatShort(amount),
              style: GameType.display(
                isSmall ? FontSizes.body : FontSizes.titleL,
                letterSpacing: 0,
              ).copyWith(color: ink, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// `.gq`: something about the game in its row of chips, with a small [picture]
/// of what it is about.
class GameChip extends StatelessWidget {
  const GameChip({
    required this.text,
    this.picture,
    this.isUrgent = false,
    super.key,
  });

  final String text;
  final Widget? picture;

  /// Something has to be done about it now.
  final bool isUrgent;

  static const _urgent = Color(0x8CC81E24);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: isUrgent ? _urgent : AmountChip._onFelt,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        ?picture,
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GameType.body(
              FontSizes.small,
              weight: GameFonts.black,
            ).copyWith(color: GameColors.onFelt),
          ),
        ),
      ],
    ),
  );
}

/// A game's row of chips (`.gchips`). Where they don't fit, the ones in a
/// [Flexible] are cut, or in a [FramePanel] all of them are a little smaller.
class GameChips extends StatelessWidget {
  const GameChips({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isNarrow = FramePanel.isRound(context);
    final row = Row(
      mainAxisSize: isNarrow ? MainAxisSize.min : MainAxisSize.max,
      spacing: Space.x6,
      children: children,
    );
    return isNarrow
        ? FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: row,
          )
        : row;
  }
}

/// The XP bar (`.xp`): a rounded track with a filled share that grows.
class XpBar extends StatelessWidget {
  const XpBar({
    required this.progress,
    this.gold = false,
    this.height = 8,
    this.maxWidth = 220,
    super.key,
  }) : _isOnCard = false;

  /// On a light card, as wide as it can be (`.rkinfo .xp`).
  const XpBar.onCard({
    required this.progress,
    this.gold = false,
    this.height = 10,
    super.key,
  }) : maxWidth = double.infinity,
       _isOnCard = true;

  /// 0 to 1.
  final double progress;

  /// The gold fill used on the menu hero (`.mhero .xp i`).
  final bool gold;
  final double height;
  final double maxWidth;
  final bool _isOnCard;

  static const track = Color(0x2EFFFFFF);
  static const _goldTrack = Color(0x47000000);
  static const _mint = Color(0xFF8FF0E6);
  static const _white = Color(0xFFFFFFFF);
  static const grow = Duration(milliseconds: 800);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final colors = gold
        ? [GameColors.gold, mixOklab(GameColors.gold, _white, .65)]
        : [c.accent, if (_isOnCard) c.accent else _mint];
    final radius = BorderRadius.circular(9);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _isOnCard
                ? c.line
                : gold
                ? _goldTrack
                : track,
            borderRadius: radius,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress.clamp(0, 1)),
              duration: Motion.of(context).isReduced ? Duration.zero : grow,
              builder: (context, share, _) => FractionallySizedBox(
                widthFactor: share,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(colors: colors),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The player's level on gold, such as "Lv 24" (`.plv em`).
class LevelTag extends StatelessWidget {
  const LevelTag(this.label, {this.isSmall = false, super.key});

  final String label;
  final bool isSmall;

  @override
  Widget build(BuildContext context) => Container(
    padding: isSmall
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: GameColors.gold,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Text(
      label,
      style: GameType.body(
        isSmall ? FontSizes.chip : FontSizes.small,
        weight: GameFonts.black,
        height: 1,
      ).copyWith(color: GameColors.goldInk),
    ),
  );
}
