import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/carrom/carrom_controls.dart';

/// The rail in the bottom bar: slides the striker along the baseline.
class CarromRail extends StatelessWidget {
  const CarromRail({
    required this.share,
    required this.label,
    required this.onSlide,
    super.key,
  });

  /// Where the striker is, 0 to 1.
  final double share;
  final String label;
  final ValueChanged<double> onSlide;

  /// How big the knob is. In a low bar with a clock round the rail it is
  /// smaller.
  static double knobIn(BuildContext context) {
    final isLow = FrameMetrics.of(context).hud < _lowBar;
    return isLow && ClockRoom.of(context) != EdgeInsets.zero ? 28 : 34;
  }

  static const double _lowBar = 64;
  static const double _bar = 16;
  static const _step = .05;

  void _nudge(double by) => onSlide((share + by).clamp(0, 1));

  @override
  Widget build(BuildContext context) => Semantics(
    slider: true,
    label: label,
    value: '${(share * 100).round()}%',
    increasedValue: '${((share + _step).clamp(0, 1) * 100).round()}%',
    decreasedValue: '${((share - _step).clamp(0, 1) * 100).round()}%',
    onIncrease: () => _nudge(_step),
    onDecrease: () => _nudge(-_step),
    // The board isn't mirrored, so neither is its rail.
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, box) {
          final room = ClockRoom.of(context);
          final knob = knobIn(context);
          final length = box.maxWidth - room.horizontal - knob;
          void slide(PointerEvent event) => onSlide(
            ((event.localPosition.dx - room.left - knob / 2) / length).clamp(
              0,
              1,
            ),
          );
          return Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: slide,
            onPointerMove: slide,
            child: Container(
              height: room == EdgeInsets.zero
                  ? carromTouch
                  : knob + room.vertical,
              padding: EdgeInsets.symmetric(horizontal: room.left),
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  const SizedBox(
                    width: double.infinity,
                    height: _bar,
                    child: CustomPaint(painter: _RailPainter()),
                  ),
                  Positioned(
                    left: length * share,
                    child: CarromKnob(size: knob, ring: 4),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _RailPainter extends CustomPainter {
  const _RailPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(box, Radius.circular(size.height));
    canvas
      ..drawRRect(
        shape.shift(const Offset(0, 1)),
        Paint()..color = CarromColors.railLight,
      )
      ..drawRRect(
        shape,
        Paint()
          ..shader = ui.Gradient.linear(
            box.topCenter,
            box.bottomCenter,
            CarromColors.rail,
          ),
      );
    paintInsetShadow(
      canvas,
      shape,
      const Offset(0, 2),
      3,
      CarromColors.railShade,
    );
  }

  @override
  bool shouldRepaint(_RailPainter old) => false;
}
