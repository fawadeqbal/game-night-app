import 'package:gn_design_system/src/game/replay_bar.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.clipcd`: counts down to the start, over everything.
class CountdownCover extends StatelessWidget {
  const CountdownCover(this.count, {super.key});

  final int count;

  static const _shade = Color(0x73000000);
  static const _shadow = Shadow(
    offset: Offset(0, 8),
    blurRadius: 30,
    color: Color(0x80000000),
  );
  static const double _size = 120;

  @override
  Widget build(BuildContext context) {
    final motion = Motion.of(context);
    return Positioned.fill(
      child: ColoredBox(
        color: _shade,
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: TweenAnimationBuilder(
              key: ValueKey(count),
              tween: Tween<double>(begin: motion.isReduced ? 1 : .3, end: 1),
              duration: motion.countdownPop,
              curve: motion.momentCurve,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Text(
                '$count',
                textScaler: TextScaler.noScaling,
                style: GameType.display(_size)
                    .copyWith(color: Colors.white, shadows: const [_shadow]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.clipdone`: the clip has been filmed and what there is to do now, over the
/// bottom of the screen.
class ClipDone extends StatelessWidget {
  const ClipDone({
    required this.title,
    required this.detail,
    required this.actions,
    super.key,
  });

  final String title;
  final String detail;

  /// Two buttons with their words.
  final List<Widget> actions;

  static const _ground = Color(0xF014080C);
  static const _shadow = BoxShadow(
    offset: Offset(0, 18),
    blurRadius: 40,
    color: Color(0x73000000),
  );

  @override
  Widget build(BuildContext context) => Positioned(
    left: Space.x12,
    right: Space.x12,
    bottom: Space.x14 + MediaQuery.paddingOf(context).bottom,
    child: Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: Surfaces.sheetMaxWidth),
        padding: const EdgeInsets.all(Space.x16),
        decoration: BoxDecoration(
          color: _ground,
          borderRadius: BorderRadius.circular(Radii.hero),
          boxShadow: const [_shadow],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.x8,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.titleL,
                  weight: GameFonts.bold,
                ).copyWith(color: Colors.white),
              ),
            ),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: GameType.body(
                FontSizes.base,
                weight: GameFonts.bold,
              ).copyWith(color: Colors.white.withValues(alpha: .8)),
            ),
            SizedBox(
              height: ReplayButton.height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.x8,
                children: [
                  for (final action in actions) Expanded(child: action),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
