import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/training/star_row.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// One challenge of a stage: its number, and the stars it gave.
class LessonTile extends StatelessWidget {
  const LessonTile({
    required this.number,
    required this.stars,
    required this.label,
    required this.onPressed,
    this.isNext = false,
    super.key,
  });

  final int number;

  /// None while it isn't solved.
  final int stars;

  /// All of it, read out.
  final String label;

  /// The one to go on with.
  final bool isNext;
  final VoidCallback onPressed;

  static const double _height = 66;
  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isSolved = stars > 0;
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: _height),
          padding: const EdgeInsets.symmetric(vertical: Space.x8),
          decoration: BoxDecoration(
            color: isSolved
                ? Color.alphaBlend(
                    GameColors.gold.withValues(alpha: .22),
                    c.card,
                  )
                : c.soft,
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(
              color: isNext ? c.accent : c.line,
              width: isNext ? 3 : 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: Space.x4,
            children: [
              Text(
                '$number',
                textScaler: TextScaler.noScaling,
                style: GameType.display(
                  FontSizes.h2,
                  letterSpacing: 0,
                ).copyWith(color: c.ink),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: StarRow(stars: stars),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
