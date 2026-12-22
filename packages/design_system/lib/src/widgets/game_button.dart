import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The web's `.btn` family.
enum GameButtonKind {
  /// `.btn`: accent fill.
  primary,

  /// `.btn.gold`: gold with a 5 px edge that squashes when pressed.
  gold,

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
    super.key,
  });

  final String label;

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

  /// Set while the action runs: a spinner with these words, and no taps.
  final String? busyLabel;

  static const _whatsApp = Color(0xFF25D366);
  static const _whatsAppInk = Color(0xFF06301A);

  bool get expand =>
      fullWidth ?? (kind != GameButtonKind.secondary && !compact);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (fill, ink) = switch (kind) {
      GameButtonKind.primary => (c.accent, c.accentInk),
      GameButtonKind.gold => (GameColors.gold, GameColors.goldInk),
      GameButtonKind.soft => (c.soft, c.ink),
      GameButtonKind.secondary => (c.line, c.ink),
      GameButtonKind.danger ||
      GameButtonKind.dangerSmall => (const Color(0x00000000), c.bad),
      GameButtonKind.dangerArmed => (c.bad, c.card),
      GameButtonKind.accent => (mixOklab(c.accent, c.card, .18), c.ink),
      GameButtonKind.whatsApp => (_whatsApp, _whatsAppInk),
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

    return Pressable(
      label: busyLabel ?? label,
      onTap: busyLabel == null ? onPressed : null,
      builder: (context, {required pressed}) {
        final gold = kind == GameButtonKind.gold;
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
            boxShadow: gold
                ? (pressed ? Shadows.goldPressed : Shadows.gold)
                : null,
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
                horizontal: compact ? Space.x22 : Space.x18,
                vertical: compact ? Space.x8 : Space.x10,
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: Space.x8,
                children: [
                  if (busyLabel != null)
                    ButtonSpinner(color: ink)
                  else if (icon != null)
                    IconTheme.merge(
                      data: IconThemeData(color: iconInk, size: iconSize),
                      child: icon!,
                    ),
                  Flexible(
                    child: Text(
                      busyLabel ?? label,
                      textAlign: TextAlign.center,
                      style: style.copyWith(color: ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        final look = pressed && !gold
            ? ColorFiltered(colorFilter: DisabledLook.pressedDim, child: box)
            : box;
        return DisabledLook(
          disabled: onPressed == null || busyLabel != null,
          child: gold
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

/// `.bspin`: the small ring that turns in a button at work.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 20,
    child: CircularProgressIndicator(
      // Standing still with reduced motion.
      value: Motion.of(context).isReduced ? .75 : null,
      strokeWidth: 3,
      color: color,
    ),
  );
}
