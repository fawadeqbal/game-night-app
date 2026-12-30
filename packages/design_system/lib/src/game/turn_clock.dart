import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/countdown.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/looping.dart';

/// The last seconds of a turn: everything about the clock turns red.
extension on Countdown {
  bool get isLow => seconds <= 5;
}

const _hurry = Color(0xFFFF4D5E);
const _hurryFill = Color(0xFFD32F3D);
const _track = Color(0x33FFFFFF);
const _hurryTrack = Color(0x59FFFFFF);

/// `.tmr`: the seconds left with a ring that empties. It beats when they are
/// nearly gone.
class TurnClockPill extends StatelessWidget {
  const TurnClockPill(this.clock, {required this.label, super.key});

  final Countdown clock;

  /// Read out, such as "9 seconds left".
  final String label;

  static const _pulse = Duration(seconds: 1);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isNarrow = MediaQuery.sizeOf(context).width <= Breakpoints.xSmall;
    final isLow = clock.isLow;
    final pill = AnimatedContainer(
      duration: Motion.of(context).fade,
      padding: const EdgeInsets.fromLTRB(4, 4, 11, 4),
      decoration: BoxDecoration(
        color: isLow ? _hurryFill : const Color(0x40000000),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          CountdownRing(
            clock,
            size: isNarrow ? 24 : 28,
            color: isLow
                ? GameColors.onFelt
                : TurnTint.of(context)?.light ?? c.accent,
            track: isLow ? _hurryTrack : _track,
          ),
          Text(
            '${clock.seconds}',
            style:
                GameType.body(
                  isNarrow ? FontSizes.body : FontSizes.base,
                  weight: GameFonts.black,
                  height: 1,
                ).copyWith(
                  color: GameColors.onFelt,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: isLow && clock.seconds > 0
          ? Looping(
              period: _pulse,
              builder: (context, turn) => AnimatedBuilder(
                animation: turn,
                child: pill,
                builder: (context, child) => Transform.scale(
                  scale: 1 + .1 * math.sin(turn.value * math.pi),
                  child: child,
                ),
              ),
            )
          : pill,
    );
  }
}

/// `.rring`: the turn's time running round the edge of the button that plays
/// it. The button shakes when it is nearly gone.
class TurnClockEdge extends StatelessWidget {
  const TurnClockEdge({
    required this.clock,
    required this.child,
    this.radius = 18,
    this.inset = 0,
    super.key,
  });

  /// Null for a turn without a limit.
  final Countdown? clock;
  final Widget child;

  /// Of [child]'s corners.
  final double radius;

  /// How much lower than [child] the line is at the top and at the bottom,
  /// for a child that is drawn smaller than it can be touched.
  final double inset;

  static const _shake = Duration(milliseconds: 500);

  @override
  Widget build(BuildContext context) {
    final clock = this.clock;
    final isLow = clock != null && clock.isLow;
    final turn = TurnTint.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (clock != null)
          Positioned.fill(
            key: const ValueKey('edge'),
            top: inset,
            bottom: inset,
            child: RunDown(
              clock,
              builder: (context, share) => CustomPaint(
                painter: _EdgePainter(
                  share: share,
                  whole: clock.whole,
                  radius: radius + _EdgePainter._out,
                  color: turn?.color ?? GameColors.of(context).accent,
                  rim: turn?.rim,
                ),
              ),
            ),
          ),
        // Always the same tree, so the button under a finger stays the same.
        KeyedSubtree(
          key: const ValueKey('button'),
          child: isLow && !Motion.of(context).isReduced
              ? Looping(
                  key: const ValueKey('shake'),
                  period: _shake,
                  builder: (context, turn) => AnimatedBuilder(
                    animation: turn,
                    child: child,
                    builder: (context, child) => Transform.rotate(
                      angle: -.035 * math.sin(turn.value * 2 * math.pi),
                      child: child,
                    ),
                  ),
                )
              : child,
        ),
      ],
    );
  }
}

class _EdgePainter extends CustomPainter {
  _EdgePainter({
    required this.share,
    required this.whole,
    required this.color,
    required this.radius,
    this.rim,
  }) : super(repaint: share);

  final Animation<double> share;
  final Duration whole;
  final Color color;

  /// Along both sides of a [color] that is too dark to be seen.
  final Color? rim;
  final double radius;

  static const double _width = 4;
  static const double _rimWidth = 6.5;
  static const double _out = 6;
  static const _edgeTrack = Color(0x26FFFFFF);

  /// How much of the second before the clock is low is gone.
  double get _gone {
    final left = share.value * whole.inMilliseconds / 1000;
    return (6 - left).clamp(0, 1).toDouble();
  }

  /// Goes over to red, by way of gold, in the second before the clock is
  /// low.
  Color get _colorNow {
    final gone = _gone * 2;
    return gone < 1
        ? Color.lerp(color, GameColors.gold, gone)!
        : Color.lerp(GameColors.gold, _hurry, gone - 1)!;
  }

  /// Measured once, not again for every frame.
  late RRect _line;
  late PathMetric _edge;
  Size? _measured;

  void _measure(Size size) {
    if (size == _measured) return;
    _measured = size;
    final box = (Offset.zero & size).inflate(_out - _width / 2);
    final line = _line = RRect.fromRectAndRadius(
      box,
      Radius.circular(math.min(radius - _width / 2, box.shortestSide / 2)),
    );
    // From the middle of the top, clockwise.
    final edge = Path()
      ..moveTo(line.center.dx, line.top)
      ..lineTo(line.right - line.trRadiusX, line.top)
      ..arcToPoint(
        Offset(line.right, line.top + line.trRadiusY),
        radius: line.trRadius,
      )
      ..lineTo(line.right, line.bottom - line.brRadiusY)
      ..arcToPoint(
        Offset(line.right - line.brRadiusX, line.bottom),
        radius: line.brRadius,
      )
      ..lineTo(line.left + line.blRadiusX, line.bottom)
      ..arcToPoint(
        Offset(line.left, line.bottom - line.blRadiusY),
        radius: line.blRadius,
      )
      ..lineTo(line.left, line.top + line.tlRadiusY)
      ..arcToPoint(
        Offset(line.left + line.tlRadiusX, line.top),
        radius: line.tlRadius,
      )
      ..close();
    _edge = edge.computeMetrics().first;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _measure(size);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width
      ..color = _edgeTrack;
    canvas.drawRRect(_line, paint);
    final left = _edge.extractPath(0, _edge.length * share.value);
    if (rim case final rim?) {
      canvas.drawPath(
        left,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _rimWidth
          ..color = rim.withValues(alpha: 1 - _gone),
      );
    }
    canvas.drawPath(left, paint..color = _colorNow);
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.share != share ||
      old.whole != whole ||
      old.color != color ||
      old.rim != rim ||
      old.radius != radius;
}
