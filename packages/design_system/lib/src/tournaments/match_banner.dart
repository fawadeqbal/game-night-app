import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/results/celebration_art.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.tlhero`: this player's match is ready, on gold. The whole banner is one
/// button.
class MatchBanner extends StatelessWidget {
  const MatchBanner({
    required this.kicker,
    required this.title,
    required this.stage,
    required this.action,
    required this.onPressed,
    super.key,
  });

  final String kicker;
  final String title;
  final String stage;
  final String action;
  final VoidCallback onPressed;

  static const double _art = 64;

  static TextStyle _text(double size, FontWeight weight) => GameType.body(
    size,
    weight: weight,
    height: 1.3,
  ).copyWith(color: GameColors.goldInk);

  @override
  Widget build(BuildContext context) => Pressable(
    label: '$kicker. $title, $stage. $action',
    onTap: onPressed,
    builder: (context, {required pressed}) => Container(
      padding: const EdgeInsets.all(Space.x12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            mixOklab(GameColors.gold, GameColors.onFelt, .7),
            GameColors.gold,
          ],
        ),
        borderRadius: BorderRadius.circular(Radii.card),
        boxShadow: Shadows.soft,
      ),
      child: Row(
        spacing: Space.x12,
        children: [
          if (!isLargeText(context))
            Container(
              width: _art,
              height: _art,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: GameColors.die.withValues(alpha: .4),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const CupArt(44),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(
                  kicker.toUpperCase(),
                  style: _text(
                    FontSizes.small,
                    GameFonts.black,
                  ).copyWith(letterSpacing: .6),
                ),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GameType.display(
                    FontSizes.h2,
                    letterSpacing: 0,
                  ).copyWith(color: GameColors.goldInk, height: 1.1),
                ),
                Text(stage, style: _text(FontSizes.label, GameFonts.extraBold)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.x16,
              vertical: Space.x10,
            ),
            decoration: BoxDecoration(
              color: GameColors.goldInk,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Text(
              action,
              style: _text(
                FontSizes.base,
                GameFonts.black,
              ).copyWith(color: GameColors.gold),
            ),
          ),
        ],
      ),
    ),
  );
}
