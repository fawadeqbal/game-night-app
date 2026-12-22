import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/rolling_dice.dart';
import 'package:material_ui/material_ui.dart';

/// The web's `.btn` family.
enum GameButtonKind {
  /// `.btn`: accent fill.
  primary,

  /// `.btn.gold`: gold with a 5 px edge that squashes when pressed.
  gold,

  /// `.btn.gemb`: [gold], for something paid with gems.
  gem,

  /// `.btn.soft`: soft fill with a 2 px line ring.
  soft,

  /// `.sec`: line fill, ink text, Nunito.
  secondary,

  /// `.btn.danger`: outlined in the error colour.
  danger,

  /// [danger] as big as [secondary], on a page.
  dangerSmall,

  /// `.danger.arm`: [dangerSmall], one tap away from happening.
  dangerArmed,

  /// `.invfb`: outlined in the accent, for the friendly way to do something.
  accent,

  /// `.wa`: opens WhatsApp.
  whatsApp;

  /// It stands on an edge.
  bool get _isRaised => this == gold || this == gem;

  bool get _isDanger => switch (this) {
    danger || dangerSmall || dangerArmed => true,
    _ => false,
  };

  /// The page's plain buttons: Nunito 16, 48 px.
  bool get _isSmall => switch (this) {
    secondary || dangerSmall || dangerArmed || accent || whatsApp => true,
    _ => false,
  };
}

/// A full-width action button: Lilita One 20, at least 54 px tall.
class GameButton extends StatelessWidget {
  const GameButton({
    required this.label,
    required this.onPressed,
    this.kind = GameButtonKind.primary,
    this.icon,
    this.fullWidth,
    this.compact = false,
    this.large = false,
    this.busyLabel,
    this.iconSize = 22,
    this.spokenLabel,
    this.isTight = false,
    super.key,
  });

  final String label;

  /// Three next to each other: on one line, as small as it takes.
  final bool isTight;

  /// Read out instead of [label], such as "Buy for 150 coins" for "150".
  final String? spokenLabel;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final GameButtonKind kind;
  final Widget? icon;
  final double iconSize;

  /// Full width, like the web's `width:100%`. When null, secondary buttons
  /// size to their label, like `.sec`, and the rest fill the width.
  final bool? fullWidth;

  /// The smaller button inside a panel (`.state .btn`): 17 px type, as
  /// wide as its label.
  final bool compact;

  /// A secondary button that matters as much as the main one.
  final bool large;

  /// Set while the action runs: the dice with these words, and no taps.
  final String? busyLabel;

  bool get expand =>
      fullWidth ?? (kind != GameButtonKind.secondary && !compact);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (fill, ink) = switch (kind) {
      GameButtonKind.primary => (c.accent, c.accentInk),
      GameButtonKind.gold => (GameColors.gold, GameColors.goldInk),
      GameButtonKind.gem => (GameColors.gem, GameColors.gemInk),
      GameButtonKind.soft => (c.soft, c.ink),
      GameButtonKind.secondary => (c.line, c.ink),
      GameButtonKind.danger ||
      GameButtonKind.dangerSmall => (const Color(0x00000000), c.bad),
      GameButtonKind.dangerArmed => (c.bad, c.card),
      GameButtonKind.accent => (mixOklab(c.accent, c.card, .18), c.ink),
      GameButtonKind.whatsApp => (GameColors.whatsApp, GameColors.whatsAppInk),
    };
    final iconInk = kind == GameButtonKind.accent ? c.accentText : ink;
    final style = compact
        ? GameType.display(FontSizes.title)
        : kind._isSmall
        ? GameType.body(
            large ? FontSizes.title : FontSizes.base,
            weight: GameFonts.extraBold,
          )
        : kind == GameButtonKind.danger
        ? GameType.display(FontSizes.titleL, letterSpacing: .02)
        : GameType.button;

    final words = Text(
      busyLabel ?? label,
      textAlign: TextAlign.center,
      style: style.copyWith(color: ink),
    );
    return Pressable(
      label: busyLabel ?? spokenLabel ?? label,
      onTap: busyLabel == null ? onPressed : null,
      builder: (context, {required pressed}) {
        final raised = kind._isRaised;
        final box = DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(Radii.button),
            border: switch (kind) {
              GameButtonKind.soft => Shadows.selected(c.line),
              _ when kind._isDanger => Border.all(color: c.bad, width: 2),
              GameButtonKind.accent => Border.all(
                color: c.accent.withValues(alpha: .55),
                width: 2,
              ),
              _ => null,
            },
            boxShadow: switch (kind) {
              GameButtonKind.gold =>
                pressed ? Shadows.goldPressed : Shadows.gold,
              GameButtonKind.gem => pressed ? Shadows.gemPressed : Shadows.gem,
              _ => null,
            },
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: large
                  ? HitTarget.input
                  : compact || kind._isSmall
                  ? HitTarget.button
                  : HitTarget.mainButton,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isTight
                    ? Space.x6
                    : compact
                    ? Space.x22
                    : Space.x18,
                vertical: compact ? Space.x8 : Space.x10,
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: isTight ? Space.x4 : Space.x8,
                children: [
                  if (busyLabel != null)
                    const RollingDice(size: RollingDice.small)
                  else if (icon != null)
                    IconTheme.merge(
                      data: IconThemeData(color: iconInk, size: iconSize),
                      child: icon!,
                    ),
                  Flexible(
                    child: isTight
                        ? FittedBox(fit: BoxFit.scaleDown, child: words)
                        : words,
                  ),
                ],
              ),
            ),
          ),
        );
        final look = pressed && !raised
            ? ColorFiltered(colorFilter: DisabledLook.pressedDim, child: box)
            : box;
        return DisabledLook(
          disabled: onPressed == null || busyLabel != null,
          child: raised
              ? PressShift(
                  pressed: pressed,
                  depth: Shadows.goldPressDepth,
                  child: look,
                )
              : look,
        );
      },
    );
  }
}
