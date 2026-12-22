import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// Colours only the profile has.
extension ProfileColors on GameColors {
  static const _goldLight = Color(0xFF875C00);

  bool get _isDark => card.computeLuminance() < .5;

  /// Gold that reads on a card.
  Color get goldText => _isDark ? GameColors.gold : _goldLight;

  /// `--pf-edge`: the thin edge of a tile.
  Color get tileEdge => _isDark
      ? mixOklab(line, const Color(0xFFFFFFFF), .875)
      : mixOklab(line, const Color(0xFF000000), .85);
}

/// How a [ProfileTile] stands out.
enum TileTone { plain, gold, accent }

/// A tile of the profile, which may lead somewhere.
class ProfileTile extends StatelessWidget {
  const ProfileTile({
    required this.label,
    required this.child,
    this.onPressed,
    this.tone = TileTone.plain,
    this.isOnCard = false,
    super.key,
  });

  /// What a screen reader says.
  final String label;
  final Widget child;
  final VoidCallback? onPressed;
  final TileTone tone;

  /// On a card instead of the felt.
  final bool isOnCard;

  static const double _radius = 18;
  static const double _height = 78;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final base = isOnCard ? c.soft : c.card;
    final (from, to, edge) = switch (tone) {
      TileTone.plain => (base, base, c.tileEdge),
      TileTone.gold => (
        mixOklab(GameColors.gold, base, .24),
        mixOklab(GameColors.gold, base, .08),
        GameColors.gold,
      ),
      TileTone.accent => (
        mixOklab(c.accent, base, .16),
        base,
        mixOklab(c.accent, base, .55),
      ),
    };
    final tile = Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x6,
        vertical: Space.x10,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [from, to],
        ),
        borderRadius: BorderRadius.circular(_radius),
        border: isOnCard && tone == TileTone.plain
            ? null
            : Border.all(color: edge),
      ),
      child: child,
    );
    final onPressed = this.onPressed;
    if (onPressed == null) {
      return Semantics(
        label: label,
        container: true,
        excludeSemantics: true,
        child: tile,
      );
    }
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) =>
          PressShift(pressed: pressed, depth: 2, child: tile),
    );
  }
}

/// `.ps`: a number and what it counts.
class FigureTile extends StatelessWidget {
  const FigureTile({
    required this.value,
    required this.label,
    this.icon,
    this.onPressed,
    this.tone = TileTone.plain,
    this.isOnCard = false,
    super.key,
  });

  final String value;
  final String label;

  /// Before the number, such as the crown of the wins.
  final Widget? icon;
  final VoidCallback? onPressed;
  final TileTone tone;
  final bool isOnCard;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final ink = tone == TileTone.gold ? c.goldText : c.ink;
    return ProfileTile(
      label: '$label, $value',
      onPressed: onPressed,
      tone: tone,
      isOnCard: isOnCard,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x2,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x4,
            children: [
              if (icon case final icon?)
                IconTheme.merge(
                  data: IconThemeData(color: ink, size: FontSizes.h2),
                  child: icon,
                ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: GameType.display(FontSizes.h1).copyWith(color: ink),
                  ),
                ),
              ),
            ],
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GameType.body(
              FontSizes.small,
              weight: GameFonts.extraBold,
              height: 1.2,
            ).copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}

/// `.pshort`: a way to one of the player's things.
class ShortcutTile extends StatelessWidget {
  const ShortcutTile({
    required this.icon,
    required this.title,
    required this.detail,
    this.onPressed,
    super.key,
  });

  final Widget icon;
  final String title;
  final String detail;
  final VoidCallback? onPressed;

  static const double _box = 34;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return ProfileTile(
      label: '$title, $detail',
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: TallScript.gap(context, Space.x3),
        children: [
          Container(
            width: _box,
            height: _box,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: mixOklab(GameColors.gold, c.card, .16),
              borderRadius: BorderRadius.circular(_box / 3),
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: c.goldText, size: FontSizes.h2),
              child: icon,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GameType.body(
              FontSizes.body,
              weight: GameFonts.black,
              height: 1.1,
            ).copyWith(color: c.ink),
          ),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: GameType.body(
              FontSizes.caption,
              weight: GameFonts.bold,
              height: 1.2,
            ).copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}

/// `.relb .pill`: how two players stand, where a button would be.
class StandingPill extends StatelessWidget {
  const StandingPill(this.label, {this.icon, this.isGood = false, super.key});

  final String label;
  final GameIconData? icon;
  final bool isGood;

  static const double _radius = 13;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final ink = isGood ? c.accentText : c.muted;
    return Container(
      constraints: const BoxConstraints(minHeight: HitTarget.button),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x10,
        vertical: Space.x6,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isGood ? mixOklab(c.accent, c.card, .1) : c.card,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(
          color: isGood ? mixOklab(c.accent, c.card, .6) : c.tileEdge,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x6,
        children: [
          if (icon case final icon?) GameIcon(icon, size: 18, color: ink),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: GameType.body(
                FontSizes.bodyL,
                weight: GameFonts.black,
              ).copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
