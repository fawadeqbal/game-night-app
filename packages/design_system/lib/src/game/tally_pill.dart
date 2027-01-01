import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/card_colors.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// Numbers that have to be in sight all the time, in the row at the top of a
/// game: what each counts, and how it stands.
class TallyPill extends StatelessWidget {
  const TallyPill(this.parts, {super.key});

  final List<(String label, String value)> parts;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: CardColors.panel,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: CardColors.panelEdge),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: 12,
          children: [
            for (final (label, value) in parts)
              Row(
                spacing: 5,
                children: [
                  Text(
                    label,
                    style: GameType.body(
                      FontSizes.small,
                      weight: GameFonts.extraBold,
                      height: 1.2,
                    ).copyWith(color: GameColors.onFelt.withValues(alpha: .8)),
                  ),
                  Text(
                    value,
                    // A score reads from left to right in every language.
                    textDirection: TextDirection.ltr,
                    style: GameType.display(
                      FontSizes.base,
                      letterSpacing: 0,
                    ).copyWith(color: GameColors.gold, height: 1.2),
                  ),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}

/// Like BarFigure, with a picture in place of the number.
class BarPicture extends StatelessWidget {
  const BarPicture({required this.picture, required this.label, super.key});

  final Widget picture;
  final String label;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        picture,
        Text(
          label,
          maxLines: 1,
          style: GameType.body(
            FontSizes.small,
            weight: GameFonts.extraBold,
            height: 1.1,
          ).copyWith(color: GameColors.onFelt.withValues(alpha: .8)),
        ),
      ],
    ),
  );
}
