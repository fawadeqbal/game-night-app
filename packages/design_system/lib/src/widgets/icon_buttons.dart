import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.ib`: a 40 px icon button on cards and sheets, muted until pressed.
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
          width: 40,
          height: 40,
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

/// `.tbtn`: a see-through button on the felt (top bar, game header).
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

  static const fill = Color(0x24FFFFFF);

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
          color: fill,
          borderRadius: BorderRadius.circular(14),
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
