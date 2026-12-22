import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:material_ui/material_ui.dart';

/// `.chal li`: one of today's challenges.
class ChallengeLine extends StatelessWidget {
  const ChallengeLine({
    required this.emoji,
    required this.title,
    required this.share,
    required this.status,
    required this.reward,
    this.action,
    super.key,
  });

  final String emoji;
  final String title;

  /// From 0 to 1.
  final double share;

  /// Such as "1/3".
  final String status;

  /// Such as "+40 XP".
  final String reward;

  /// Swaps it for another.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isDone = share >= 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MergeSemantics(
          child: Row(
            spacing: Space.x10,
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  width: _emoji,
                  child: Text(
                    isDone ? '✅' : emoji,
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.x4,
                  children: [
                    Text(
                      title,
                      style: GameType.body(
                        FontSizes.bodyL,
                        weight: GameFonts.black,
                      ).copyWith(color: c.ink),
                    ),
                    ExcludeSemantics(
                      child: XpBar.onCard(
                        progress: share,
                        gold: isDone,
                        height: 7,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    status,
                    style: GameType.body(
                      FontSizes.bodyL,
                      weight: GameFonts.black,
                    ).copyWith(color: c.ink),
                  ),
                  Text(
                    reward,
                    style: GameType.body(
                      FontSizes.label,
                      weight: GameFonts.extraBold,
                    ).copyWith(color: c.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (action case final action?)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: _emoji + Space.x10,
              top: Space.x4,
            ),
            child: IntrinsicWidth(child: action),
          ),
      ],
    );
  }

  static const double _emoji = 30;
}
