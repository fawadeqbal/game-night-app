import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:material_ui/material_ui.dart';

/// `.qtgoal`: how close the player is to the next thing, on the felt.
class GoalStrip extends StatelessWidget {
  const GoalStrip({required this.text, this.icon, this.progress, super.key});

  final String text;
  final Widget? icon;

  /// From 0 to 1. Without it there is no bar.
  final double? progress;

  static const _fill = Color(0x47000000);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.x12,
      vertical: Space.x10,
    ),
    decoration: BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x6,
      children: [
        Row(
          spacing: Space.x8,
          children: [
            if (icon case final icon?)
              IconTheme.merge(
                data: const IconThemeData(size: 16, color: GameColors.onFelt),
                child: icon,
              ),
            Expanded(
              child: Text(
                text,
                style: GameType.body(
                  FontSizes.label,
                  weight: GameFonts.extraBold,
                ).copyWith(color: GameColors.onFelt),
              ),
            ),
          ],
        ),
        if (progress case final progress?)
          XpBar(progress: progress, gold: true, maxWidth: double.infinity),
      ],
    ),
  );
}
