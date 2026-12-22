import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';

/// One coin on its way from one thing on the screen to another.
@immutable
final class CoinFlight {
  const CoinFlight(this.from, this.to, {required this.start});

  /// Several at once, from each of [from] in turn.
  static List<CoinFlight> waves(
    List<GlobalKey> from,
    GlobalKey to, {
    required int coins,
    Duration start = Duration.zero,
    Duration wave = const Duration(milliseconds: 160),
    Duration gap = const Duration(milliseconds: 70),
  }) => [
    for (final (i, key) in from.indexed)
      for (var coin = 0; coin < coins; coin++)
        CoinFlight(key, to, start: start + wave * i + gap * coin),
  ];

  /// What they start and end on.
  final GlobalKey from;
  final GlobalKey to;

  /// Since the animation began.
  final Duration start;

  /// In the air (`fcfly`).
  static const time = Duration(milliseconds: 720);

  Duration get end => start + time;

  /// How many of [flights] are there after [now].
  static int landed(List<CoinFlight> flights, Duration now) =>
      flights.where((flight) => flight.end <= now).length;

  /// When the last of [flights] is there.
  static Duration endOf(List<CoinFlight> flights) => flights.fold(
    Duration.zero,
    (last, flight) => flight.end > last ? flight.end : last,
  );
}

/// Draws [flights] over [child] as [animation] runs through [time]. All of them
/// are one picture, so many coins cost no more than one.
class CoinFlights extends StatelessWidget {
  const CoinFlights({
    required this.animation,
    required this.time,
    required this.flights,
    required this.child,
    super.key,
  });

  final Animation<double> animation;
  final Duration time;
  final List<CoinFlight> flights;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _FlightPainter(animation, time, flights, context),
    child: child,
  );
}

class _FlightPainter extends CustomPainter {
  _FlightPainter(this.animation, this.time, this.flights, this.context)
    : super(repaint: animation);

  final Animation<double> animation;
  final Duration time;
  final List<CoinFlight> flights;
  final BuildContext context;

  static const double _size = 26;
  static const _curve = Cubic(.45, 0, .6, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final now = time * animation.value;
    for (final (i, flight) in flights.indexed) {
      final t =
          (now - flight.start).inMicroseconds / CoinFlight.time.inMicroseconds;
      if (t <= 0 || t >= 1) continue;
      final from = _centreOf(flight.from);
      final to = _centreOf(flight.to);
      if (from == null || to == null) return;
      _coin(canvas, i, _curve.transform(t), from, to, isNew: t < .12 ? t : 1);
    }
  }

  void _coin(
    Canvas canvas,
    int i,
    double t,
    Offset from,
    Offset to, {
    required double isNew,
  }) {
    // Each its own way, and the same in every frame.
    double spread(int salt) => ((i * 37 + salt * 17) % 20) / 10 - 1;
    final start = from + Offset(spread(1) * 9, spread(2) * 6);
    final end = to + Offset(spread(3) * 7, spread(4) * 4);
    final height = 66 + 30 * spread(5);
    final at =
        Offset.lerp(start, end, t)! - Offset(0, height * math.sin(t * math.pi));
    final scale = t < .5 ? .5 + 1.3 * t : 1.15 - .8 * (t - .5);
    final side = _size * scale * (isNew < 1 ? isNew / .12 : 1);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(2 * math.pi * t)
      ..translate(-side / 2, -side / 2);
    CoinIcon.paint(canvas, side);
    canvas.restore();
  }

  Offset? _centreOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    final here = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || here is! RenderBox) return null;
    return box.localToGlobal(box.size.center(Offset.zero), ancestor: here);
  }

  @override
  bool shouldRepaint(_FlightPainter old) => old.flights != flights;
}
