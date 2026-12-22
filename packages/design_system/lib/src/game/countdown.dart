import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/tokens/motion.dart';

/// Time that runs out: what is [left] of the [whole].
@immutable
final class Countdown {
  const Countdown({
    required this.left,
    required this.whole,
    this.isRunning = true,
  });

  final Duration left;
  final Duration whole;

  /// False while it waits to go on.
  final bool isRunning;

  /// Whole seconds, rounded up.
  int get seconds => (left.inMilliseconds / 1000).ceil();

  /// How much is left, 1 to 0.
  double get share => whole == Duration.zero
      ? 0
      : (left.inMicroseconds / whole.inMicroseconds).clamp(0, 1);

  @override
  bool operator ==(Object other) =>
      other is Countdown &&
      other.left == left &&
      other.whole == whole &&
      other.isRunning == isRunning;

  @override
  int get hashCode => Object.hash(left, whole, isRunning);
}

/// Every clock that empties is drawn by this one, so that they all run out the
/// same way: without steps, on every frame. It needs a new [Countdown] only to
/// stay right, such as once a second. With reduced motion it takes a step then.
///
/// Only what [builder] draws from the animation is painted again.
class RunDown extends StatefulWidget {
  const RunDown(this.countdown, {required this.builder, super.key});

  final Countdown countdown;

  /// Gets the share that is left, 1 to 0.
  final Widget Function(BuildContext context, Animation<double> share) builder;

  @override
  State<RunDown> createState() => _RunDownState();
}

class _RunDownState extends State<RunDown> with SingleTickerProviderStateMixin {
  late final _share = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(RunDown old) {
    super.didUpdateWidget(old);
    if (old.countdown != widget.countdown) _sync();
  }

  void _sync() {
    final countdown = widget.countdown;
    _share.value = countdown.share;
    if (!countdown.isRunning || Motion.of(context).isReduced) return;
    unawaited(_share.animateTo(0, duration: countdown.left));
  }

  @override
  void dispose() {
    _share.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: widget.builder(context, _share));
}

/// A ring that empties, in any size.
class CountdownRing extends StatelessWidget {
  const CountdownRing(
    this.countdown, {
    required this.size,
    required this.color,
    this.track = const Color(0x33FFFFFF),
    super.key,
  });

  final Countdown countdown;
  final double size;
  final Color color;

  /// Of the part that is gone.
  final Color track;

  @override
  Widget build(BuildContext context) => RunDown(
    countdown,
    builder: (context, share) => CustomPaint(
      size: Size.square(size),
      painter: _RingPainter(share: share, color: color, track: track),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.share,
    required this.color,
    required this.track,
  }) : super(repaint: share);

  final Animation<double> share;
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
    if (share.value <= 0) return;
    canvas.drawArc(
      ring,
      -math.pi / 2,
      2 * math.pi * share.value,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.share != share || old.color != color || old.track != track;
}
