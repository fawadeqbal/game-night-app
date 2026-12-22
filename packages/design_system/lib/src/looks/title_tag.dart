import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.ptitle`: a title to wear next to a name.
class TitleTag extends StatelessWidget {
  const TitleTag(this.title, {this.isBig = false, super.key});

  final String title;

  /// `.tprev`: to look at in the locker.
  final bool isBig;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: GameColors.gold,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Padding(
      padding: isBig
          ? const EdgeInsets.symmetric(
              horizontal: Space.x14,
              vertical: Space.x10,
            )
          : const EdgeInsets.symmetric(horizontal: Space.x8),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style:
            (isBig
                    ? GameType.display(FontSizes.titleL)
                    : GameType.body(FontSizes.label, weight: GameFonts.black))
                .copyWith(color: GameColors.goldInk),
      ),
    ),
  );
}
