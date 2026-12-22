import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/looping.dart';

/// What is left of a turn.
@immutable
final class TurnClock {
  const TurnClock({required this.seconds, required this.share});

  /// Whole seconds, rounded up.
  final int seconds;

  /// How much of the turn is left, 1 to 0.
  final double share;

  static const _lowFrom = 5;

  /// Hurry: everything about the clock turns red.
  bool get isLow => seconds <= _lowFrom;

  static const hurry = Color(0xFFFF4D5E);
  static const _hurryFill = Color(0xFFD32F3D);
  static const _track = Color(0x33FFFFFF);
  static const _hurryTrack = Color(0x59FFFFFF);
  static const _edgeTrack = Color(0x26FFFFFF);

  @override
  bool operator ==(Object other) =>
      other is TurnClock && other.seconds == seconds && other.share == share;

  @override
  int get hashCode => Object.hash(seconds, share);
}

/// `.tmr`: the seconds left with a ring that empties. It beats when they are
/// nearly gone.
class TurnClockPill extends StatelessWidget {
  const TurnClockPill(this.clock, {required this.label, super.key});

  final TurnClock clock;

  /// Read out, such as "9 seconds left".
  final String label;

  static const _pulse = Duration(seconds: 1);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isNarrow = MediaQuery.sizeOf(context).width <= Breakpoints.xSmall;
    final isLow = clock.isLow;
    final pill = Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 11, 4),
      decoration: BoxDecoration(
        color: isLow ? TurnClock._hurryFill : const Color(0x40000000),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          CustomPaint(
            size: Size.square(isNarrow ? 24 : 28),
            painter: _RingPainter(
              share: clock.share,
              color: isLow ? GameColors.onFelt : c.accent,
              track: isLow ? TurnClock._hurryTrack : TurnClock._track,
            ),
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

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.share,
    required this.color,
    required this.track,
  });

  final double share;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 36;
    final ring = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: 15.5 * k,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4 * k
      ..color = track;
    canvas.drawOval(ring, paint);
    if (share <= 0) return;
    canvas.drawArc(
      ring,
      -math.pi / 2,
      2 * math.pi * share,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.share != share || old.color != color || old.track != track;
}

/// `.rring`: the turn's time running round the edge of the button that plays
/// it. The button shakes when it is nearly gone.
class TurnClockEdge extends StatelessWidget {
  const TurnClockEdge({
    required this.clock,
    required this.child,
    this.radius = 18,
    super.key,
  });

  /// Null for a turn without a limit.
  final TurnClock? clock;
  final Widget child;

  /// Of [child]'s corners.
  final double radius;

  static const _shake = Duration(milliseconds: 500);

  @override
  Widget build(BuildContext context) {
    final clock = this.clock;
    final isLow = clock != null && clock.isLow;
    return CustomPaint(
      painter: clock == null
          ? null
          : _EdgePainter(
              share: clock.share,
              radius: radius + _EdgePainter._out,
              color: isLow ? TurnClock.hurry : GameColors.of(context).accent,
            ),
      // Always the same tree, so the button under a finger stays the same.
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
    );
  }
}

class _EdgePainter extends CustomPainter {
  const _EdgePainter({
    required this.share,
    required this.color,
    required this.radius,
  });

  final double share;
  final Color color;
  final double radius;

  static const double _width = 4;
  static const double _out = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final line = RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(_out - _width / 2),
      Radius.circular(radius - _width / 2),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width
      ..color = TurnClock._edgeTrack;
    canvas.drawRRect(line, paint);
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
    final metric = edge.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * share),
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.share != share || old.color != color || old.radius != radius;
}
