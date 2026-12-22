import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/results/confetti.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.rpop`: what was just collected or bought, for a moment in the middle of
/// the screen.
class RewardPop extends StatelessWidget {
  const RewardPop({required this.title, required this.rewards, super.key});

  final String title;

  /// `RewardChips`, or null when there is nothing to count.
  final Widget? rewards;

  static const double _radius = 24;
  static const double _least = 220;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Confetti(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: Motion.of(context).isReduced ? 1 : .7, end: 1),
            duration: Motion.of(context).fade,
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              constraints: const BoxConstraints(minWidth: _least),
              margin: const EdgeInsets.all(Space.x18),
              padding: const EdgeInsets.all(Space.x18),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(_radius),
                boxShadow: Shadows.sheet,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: Space.x8,
                children: [
                  const ExcludeSemantics(
                    child: Text(
                      '🎉',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(fontSize: 40),
                    ),
                  ),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GameType.display(
                      FontSizes.titleL,
                      letterSpacing: 0,
                    ).copyWith(color: c.ink),
                  ),
                  ?rewards,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
