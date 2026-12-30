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

/// What a clock keeps for itself round what it runs round. That draws nothing
/// there, so nothing lies over the time or under it.
class ClockRoom extends InheritedWidget {
  const ClockRoom({required this.room, required super.child, super.key});

  final EdgeInsets room;

  /// Nothing without a clock.
  static EdgeInsets of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClockRoom>()?.room ??
      EdgeInsets.zero;

  @override
  bool updateShouldNotify(ClockRoom old) => old.room != room;
}

/// `.rring`: the turn's time running round the edge of the button that plays
/// it. It shakes when it is nearly gone.
///
/// The line is inside of this, and [child] keeps the [ClockRoom] free.
class TurnClockEdge extends StatelessWidget {
  const TurnClockEdge({
    required this.clock,
    required this.child,
    this.isTimed,
    this.radius = 18,
    this.foot = 0,
    super.key,
  });

  /// Null while no time runs.
  final Countdown? clock;
  final Widget child;

  /// Whether turns have a limit, so that the line has its room before the time
  /// runs too. Without it, that is when there is a [clock].
  final bool? isTimed;

  /// Of [child]'s corners.
  final double radius;

  /// How far [child] is drawn below its box, such as the edge of a button.
  final double foot;

  static const double _line = 4;
  static const double _gap = 3;

  /// The line, and what is between it and what it runs round.
  static const double lane = _line + _gap;

  static const _shake = Duration(milliseconds: 500);

  @override
  Widget build(BuildContext context) {
    final clock = this.clock;
    if (!(isTimed ?? clock != null)) return child;
    final isLow = clock != null && clock.isLow;
    final turn = TurnTint.of(context);
    final whole = Stack(
      children: [
        ClockRoom(
          room: const EdgeInsets.all(lane) + EdgeInsets.only(bottom: foot),
          child: child,
        ),
        if (clock != null)
          Positioned.fill(
            child: IgnorePointer(
              child: RunDown(
                clock,
                builder: (context, share) => CustomPaint(
                  painter: _EdgePainter(
                    share: share,
                    whole: clock.whole,
                    radius: radius + lane,
                    color: turn?.light ?? GameColors.of(context).accent,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    if (!isLow || Motion.of(context).isReduced) return whole;
    return Looping(
      period: _shake,
      builder: (context, turn) => AnimatedBuilder(
        animation: turn,
        child: whole,
        builder: (context, child) => Transform.rotate(
          angle: -.035 * math.sin(turn.value * 2 * math.pi),
          child: child,
        ),
      ),
    );
  }
}

class _EdgePainter extends CustomPainter {
  _EdgePainter({
    required this.share,
    required this.whole,
    required this.color,
    required this.radius,
  }) : super(repaint: share);

  final Animation<double> share;
  final Duration whole;
  final Color color;

  /// Of the corners outside of the line.
  final double radius;

  static const double _width = TurnClockEdge._line;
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
    final box = (Offset.zero & size).deflate(_width / 2);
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
    canvas.drawPath(left, paint..color = _colorNow);
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.share != share ||
      old.whole != whole ||
      old.color != color ||
      old.radius != radius;
}
