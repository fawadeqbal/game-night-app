import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/home/card_parts.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/training/star_row.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The shot of the day on Home, like a trophy: what is left to do, or how it
/// went.
class ShotCard extends StatelessWidget {
  const ShotCard({
    required this.picture,
    required this.title,
    required this.detail,
    required this.action,
    required this.onPressed,
    this.stars,
    this.starsLabel,
    this.isWaiting = true,
    super.key,
  });

  /// About 40 wide.
  final Widget picture;
  final String title;
  final String detail;

  /// On the button.
  final String action;
  final VoidCallback onPressed;

  /// Null until it is solved. The label is for a screen reader.
  final int? stars;
  final String? starsLabel;

  /// It hasn't been played yet, so the button is gold.
  final bool isWaiting;

  static const double _radius = 16;
  static const _quiet = Color(0x33FFFFFF);
  static const _detail = Color(0xFFF7E2B5);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    const white = GameColors.onFelt;
    return Pressable(
      label: [title, detail, ?starsLabel, action].join(', '),
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.x10,
            Space.x6,
            Space.x8,
            Space.x6,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [c.trophyHi, c.trophy]),
            border: Border.all(color: GameColors.goldEdge, width: 2),
            borderRadius: BorderRadius.circular(_radius),
            boxShadow: [cssShadow(0, 10, 24, const Color(0x40000000))],
          ),
          child: Row(
            spacing: Space.x10,
            children: [
              picture,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GameType.display(
                        FontSizes.titleL,
                        letterSpacing: 0,
                      ).copyWith(color: white, height: 1.15),
                    ),
                    Row(
                      spacing: Space.x6,
                      children: [
                        if (stars case final stars?)
                          StarRow(stars: stars, isOnFelt: true),
                        Flexible(
                          child: Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GameType.body(
                              FontSizes.label,
                              weight: GameFonts.extraBold,
                            ).copyWith(color: _detail),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              CardTag(
                action,
                fill: isWaiting ? GameColors.gold : _quiet,
                ink: isWaiting ? GameColors.goldInk : white,
                isPressed: pressed,
                radius: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
