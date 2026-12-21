import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/game_bar.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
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
    super.key,
  });

  final String label;
  final Widget? icon;
  final bool showLabel;
  final VoidCallback? onPressed;

  static const double radius = 14;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onPressed,
    builder: (context, {required pressed}) {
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
          color: GameBarButton.fill,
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
                data: const IconThemeData(color: GameColors.onFelt, size: 22),
                child: icon!,
              ),
            if (showLabel)
              Text(
                label,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.extraBold,
                ).copyWith(color: GameColors.onFelt),
              ),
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
