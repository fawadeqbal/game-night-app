import 'package:gn_design_system/src/color/game_colors.dart';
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
    super.key,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final GameButtonKind kind;
  final Widget? icon;

  /// Full width, like the web's `width:100%`. When null, secondary buttons
  /// size to their label, like `.sec`, and the rest fill the width.
  final bool? fullWidth;

  /// The smaller button inside a panel (`.state .btn`): 17 px type, as
  /// wide as its label.
  final bool compact;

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
      GameButtonKind.danger => (const Color(0x00000000), c.bad),
    };
    final style = compact
        ? GameType.display(FontSizes.title)
        : kind == GameButtonKind.secondary
        ? GameType.body(FontSizes.base, weight: GameFonts.extraBold)
        : kind == GameButtonKind.danger
        ? GameType.display(FontSizes.titleL, letterSpacing: .02)
        : GameType.button;

    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) {
        final gold = kind == GameButtonKind.gold;
        final box = DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(Radii.button),
            border: switch (kind) {
              GameButtonKind.soft => Shadows.selected(c.line),
              GameButtonKind.danger => Border.all(color: c.bad, width: 2),
              _ => null,
            },
            boxShadow: gold
                ? (pressed ? Shadows.goldPressed : Shadows.gold)
                : null,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: compact || kind == GameButtonKind.secondary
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
                  if (icon != null)
                    IconTheme.merge(
                      data: IconThemeData(color: ink, size: 22),
                      child: icon!,
                    ),
                  Flexible(
                    child: Text(
                      label,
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
          disabled: onPressed == null,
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
