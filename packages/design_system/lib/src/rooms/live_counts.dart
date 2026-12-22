import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:gn_design_system/src/widgets/pulse_dot.dart';
import 'package:material_ui/material_ui.dart';

/// `.olive`: how many are here now, on small dark pills. The first has the
/// live dot.
class LiveCounts extends StatelessWidget {
  const LiveCounts(this.counts, {this.isLive = true, super.key});

  /// Such as "3 online".
  final List<String> counts;

  /// False while there is no connection to count with.
  final bool isLive;

  static const _fill = Color(0x38000000);

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.x6,
    runSpacing: Space.x6,
    children: [
      for (final (i, count) in counts.indexed)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: _fill,
            borderRadius: BorderRadius.circular(Radii.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x6,
            children: [
              if (i == 0)
                PulseDot(
                  color: isLive ? PulseDot.online : PulseDot.off,
                  isStill: !isLive,
                ),
              Text(
                count,
                style: GameType.body(
                  FontSizes.body,
                  weight: GameFonts.extraBold,
                ).copyWith(color: GameColors.onFelt),
              ),
            ],
          ),
        ),
    ],
  );
}

/// `.radar`: rings going out while nothing is found yet.
class Radar extends StatelessWidget {
  const Radar({this.size = 72, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Looping(
      period: Motion.of(context).momentGlow,
      builder: (context, turn) => CustomPaint(
        size: Size.square(size),
        painter: _RadarPainter(turn, GameColors.of(context).accent),
      ),
    ),
  );
}

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.turn, this.color) : super(repaint: turn);

  final Animation<double> turn;
  final Color color;

  static const double _line = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final most = size.width / 2 - _line / 2;
    for (final start in const [.35, .85]) {
      final out = Curves.easeOut.transform((turn.value + start) % 1);
      canvas.drawCircle(
        size.center(Offset.zero),
        most * (.45 + .55 * out),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _line
          ..color = color.withValues(alpha: .9 * (1 - out)),
      );
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) => old.color != color;
}
