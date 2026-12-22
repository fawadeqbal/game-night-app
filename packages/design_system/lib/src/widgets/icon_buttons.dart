import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/game_bar.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/count_badge.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.ib`: a 48 px icon button on cards and sheets, muted until pressed.
class GameIconButton extends StatelessWidget {
  const GameIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => DisabledLook(
        disabled: onPressed == null,
        child: Container(
          width: HitTarget.button,
          height: HitTarget.button,
          decoration: BoxDecoration(
            color: pressed ? c.soft : null,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: IconTheme.merge(
            data: IconThemeData(color: c.muted, size: 20),
            child: icon,
          ),
        ),
      ),
    );
  }
}

/// `.tbtn`: a dark glass button on the felt (top bar, game header).
class FeltButton extends StatelessWidget {
  const FeltButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.showLabel = true,
    this.count = 0,
    super.key,
  }) : _isGold = false;

  /// The main one of a row (`.tbtn.goldb`).
  const FeltButton.gold({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  }) : showLabel = true,
       count = 0,
       _isGold = true;

  final String label;
  final Widget? icon;
  final bool showLabel;
  final VoidCallback? onPressed;

  /// How much there is behind it. None is not shown.
  final int count;
  final bool _isGold;

  static const double radius = 14;

  @override
  Widget build(BuildContext context) => Pressable(
    label: count > 0 ? '$label, $count' : label,
    onTap: onPressed,
    builder: (context, {required pressed}) {
      final ink = _isGold ? GameColors.goldInk : GameColors.onFelt;
      final box = Container(
        constraints: const BoxConstraints(
          minWidth: HitTarget.button,
          minHeight: HitTarget.button,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x12,
          vertical: Space.x6,
        ),
        decoration: BoxDecoration(
          color: _isGold ? GameColors.gold : GameBarButton.fill,
          borderRadius: BorderRadius.circular(radius),
        ),
        foregroundDecoration: const InsetShine(
          radius: radius,
          color: GameBarButton.shine,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Space.x8,
          children: [
            if (icon != null)
              IconTheme.merge(
                data: IconThemeData(color: ink, size: 22),
                child: icon!,
              ),
            if (showLabel)
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GameType.body(
                    FontSizes.base,
                    weight: GameFonts.extraBold,
                  ).copyWith(color: ink),
                ),
              ),
            // Its own height, however tall the button is.
            if (count > 0)
              UnconstrainedBox(child: CountBadge.live(count: count)),
          ],
        ),
      );
      return DisabledLook(
        disabled: onPressed == null,
        child: pressed
            ? ColorFiltered(colorFilter: DisabledLook.pressedDim, child: box)
            : box,
      );
    },
  );
}

/// Felt buttons of one width beside each other, or one under the other with
/// large text.
class FeltButtonRow extends StatelessWidget {
  const FeltButtonRow(this.buttons, {super.key});

  final List<FeltButton> buttons;

  @override
  Widget build(BuildContext context) => isLargeText(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x8,
          children: buttons,
        )
      : IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x8,
            children: [for (final button in buttons) Expanded(child: button)],
          ),
        );
}
