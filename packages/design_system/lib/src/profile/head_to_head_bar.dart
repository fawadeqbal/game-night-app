import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/profile/profile_tiles.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.h2h`: the wins of two players against each other.
class HeadToHeadBar extends StatelessWidget {
  const HeadToHeadBar({
    required this.title,
    required this.detail,
    required this.mine,
    required this.theirs,
    required this.spokenLabel,
    super.key,
  });

  /// "You vs Sara".
  final String title;

  /// "3 games together".
  final String detail;
  final int mine;
  final int theirs;
  final String spokenLabel;

  static const double _bar = 9;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final won = mine + theirs;
    TextStyle number(Color color) =>
        GameType.display(FontSizes.h2).copyWith(color: color);
    return Semantics(
      label: spokenLabel,
      container: true,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x12,
          vertical: Space.x10,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.button),
          border: Border.all(color: c.tileEdge),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x6,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: Space.x8,
              children: [
                Text(
                  title,
                  style: GameType.body(
                    FontSizes.label,
                    weight: GameFonts.black,
                  ).copyWith(color: c.ink),
                ),
                Text(
                  detail,
                  style: GameType.body(
                    FontSizes.small,
                    weight: GameFonts.extraBold,
                  ).copyWith(color: c.muted),
                ),
              ],
            ),
            Row(
              spacing: Space.x10,
              children: [
                Text('$mine', style: number(c.goldText)),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: Container(
                      height: _bar,
                      color: mixOklab(c.accent, c.card, .55),
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: won == 0 ? .5 : mine / won,
                        heightFactor: 1,
                        child: const ColoredBox(color: GameColors.gold),
                      ),
                    ),
                  ),
                ),
                Text('$theirs', style: number(c.ink)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
