import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:material_ui/material_ui.dart';

/// How well something was done: [stars] of [most] in gold.
class StarRow extends StatelessWidget {
  const StarRow({
    required this.stars,
    this.most = 3,
    this.size = 14,
    this.isNew = false,
    this.isOnFelt = false,
    super.key,
  });

  final int stars;
  final int most;
  final double size;

  /// They were just won, so they pop in one after the other.
  final bool isNew;
  final bool isOnFelt;

  static const _offFelt = Color(0x33FFFFFF);
  static const _step = .22;

  @override
  Widget build(BuildContext context) {
    final off = isOnFelt ? _offFelt : GameColors.of(context).line;
    Widget star(int at) => GameIcon(
      GameIcons.star,
      size: size,
      color: at < stars ? GameColors.gold : off,
    );
    final motion = Motion.of(context);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var at = 0; at < most; at++)
            if (!isNew || motion.isReduced || at >= stars)
              star(at)
            else
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: motion.momentEntrance,
                curve: Interval(
                  at * _step,
                  at * _step + .5,
                  curve: motion.momentCurve,
                ),
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: star(at),
              ),
        ],
      ),
    );
  }
}
