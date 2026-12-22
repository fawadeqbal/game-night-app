import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.seanav`: a card that opens another page.
class NavCard extends StatelessWidget {
  const NavCard({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onPressed,
    super.key,
  });

  final GameIconData icon;
  final String title;
  final String detail;
  final VoidCallback onPressed;

  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: '$title. $detail',
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: 1,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x14,
            vertical: Space.x12,
          ),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(_radius),
            boxShadow: Shadows.soft,
          ),
          child: Row(
            spacing: Space.x12,
            children: [
              GameIcon(icon, size: 30, color: c.accentText),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: TallScript.gap(context),
                  children: [
                    Text(
                      title,
                      style: GameType.display(FontSizes.h3)
                          .copyWith(color: c.ink, height: 1.1),
                    ),
                    Text(
                      detail,
                      style: GameType.body(
                        FontSizes.label,
                        weight: GameFonts.bold,
                        height: 1.3,
                      ).copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              GameIcon(
                GameIcons.chev,
                size: FontSizes.h2,
                color: c.muted,
                flips: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
