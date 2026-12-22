import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:gn_design_system/src/widgets/rolling_die.dart';
import 'package:material_ui/material_ui.dart';

/// `.waiting`: what the game waits for, with dots that come and go. Read out
/// when it changes.
class WaitingStrip extends StatelessWidget {
  const WaitingStrip(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(Space.x14),
        decoration: BoxDecoration(
          color: c.soft,
          borderRadius: BorderRadius.circular(Radii.button),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Space.x10,
          children: [
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.extraBold,
                ).copyWith(color: c.ink),
              ),
            ),
            const WaitingDots(),
          ],
        ),
      ),
    );
  }
}

/// `.dots`: three dots, one after the other.
class WaitingDots extends StatelessWidget {
  const WaitingDots({super.key});

  static const _size = Size(36, 8);

  @override
  Widget build(BuildContext context) => Looping(
    period: const Duration(milliseconds: 1200),
    builder: (context, turn) => CustomPaint(
      size: _size,
      painter: _DotsPainter(GameColors.of(context).accent, turn),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color, this.turn) : super(repaint: turn);

  final Color color;
  final Animation<double> turn;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2;
    for (var i = 0; i < 3; i++) {
      // Full, faint half way, and full again (`@keyframes blink`).
      final t = (turn.value - i / 6) % 1;
      final shown = turn.value == 0 ? 1.0 : .2 + .8 * (2 * t - 1).abs();
      canvas.drawCircle(
        Offset(size.width / 2 + (i - 1) * 12.0, r),
        r,
        Paint()..color = color.withValues(alpha: shown),
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}

/// `.loading`: a die rolls while a screen opens, with a line about it.
class LoadingDie extends StatelessWidget {
  const LoadingDie(this.text, {super.key});

  final String text;

  static const double _ink = .9;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x14,
      children: [
        const RollingDie(size: RollingDie.page),
        Text(
          text,
          textAlign: TextAlign.center,
          style: GameType.body(
            FontSizes.base,
            weight: GameFonts.bold,
          ).copyWith(color: GameColors.onFelt.withValues(alpha: _ink)),
        ),
      ],
    ),
  );
}

/// The die where part of a card is still loading, as high as what comes.
class LoadingArea extends StatelessWidget {
  const LoadingArea({required this.height, this.label, super.key});

  final double height;

  /// For a screen reader, when nothing beside it says so.
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    liveRegion: label != null,
    child: SizedBox(
      height: height,
      // What is on this phone is here within a moment, without the die.
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0, end: 1),
        duration: Motion.of(context).turn,
        curve: const Interval(.5, 1),
        builder: (_, shown, child) => Opacity(opacity: shown, child: child),
        child: const Center(child: RollingDie()),
      ),
    ),
  );
}
