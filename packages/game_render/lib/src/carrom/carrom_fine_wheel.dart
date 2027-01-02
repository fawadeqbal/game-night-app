import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/carrom/carrom_controls.dart';

/// A wheel that turns the line a little: a tenth of a degree for a pixel, for
/// the last touch.
class CarromFineWheel extends StatefulWidget {
  const CarromFineWheel({
    required this.label,
    this.onTurn,
    this.isLight = false,
    super.key,
  });

  final String label;

  /// Turns the line by so many degrees, clockwise. Null when it isn't theirs
  /// to turn: it stays where it is, but dimmed.
  final ValueChanged<double>? onTurn;

  /// For a game that draws the whole screen again all the time: its shade is a
  /// few lines and not a blur, which looks the same and costs a phone less.
  final bool isLight;

  @override
  State<CarromFineWheel> createState() => _CarromFineWheelState();
}

class _CarromFineWheelState extends State<CarromFineWheel> {
  static const _degrees = .1;
  static const _step = .25;

  int? _finger;
  double _rolled = 0;

  bool get _isMine => widget.onTurn != null;

  void _lift(PointerEvent event) {
    if (event.pointer != _finger) return;
    setState(() => _finger = null);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    slider: true,
    enabled: _isMine,
    label: widget.label,
    value: '',
    increasedValue: '',
    decreasedValue: '',
    onIncrease: _isMine ? () => widget.onTurn!(_step) : null,
    onDecrease: _isMine ? () => widget.onTurn!(-_step) : null,
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) => _finger == null && _isMine
          ? setState(() => _finger = event.pointer)
          : null,
      onPointerMove: (event) {
        // Its own way down, for one that lies on its side.
        final by = event.localDelta.dy;
        if (event.pointer != _finger || by == 0 || !_isMine) return;
        setState(() => _rolled += by);
        widget.onTurn!(by * _degrees);
      },
      onPointerUp: _lift,
      onPointerCancel: _lift,
      child: SizedBox(
        width: carromTouch,
        child: Center(
          child: Opacity(
            opacity: _isMine ? 1 : .5,
            child: CustomPaint(
              size: const Size(carromControl, double.infinity),
              painter: _WheelPainter(
                _rolled,
                isLight: widget.isLight,
                ring: _finger == null
                    ? null
                    : TurnTint.of(context)?.light ??
                          GameColors.of(context).accent,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter(this.rolled, {required this.isLight, this.ring});

  final double rolled;
  final bool isLight;
  final Color? ring;

  /// From one tooth to the next, where it faces the player.
  static const double _tooth = 9;

  /// How far round it can be seen, up and down from its middle.
  static const _seen = 75 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = paintCarromCase(canvas, size);
    if (ring case final ring?) {
      canvas.drawRRect(
        slot.inflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ring,
      );
    }
    final box = slot.outerRect;
    canvas
      ..save()
      ..clipRRect(slot)
      ..drawRect(
        box,
        Paint()
          ..shader = ui.Gradient.linear(
            box.topCenter,
            box.bottomCenter,
            CarromColors.wheel,
            const [0, .25, .5, .75, 1],
          ),
      );
    // It is round, so the teeth lie closer together toward its ends.
    final radius = box.height / 2 / math.sin(_seen);
    final step = _tooth / radius;
    for (
      var turn = -_seen + (rolled / radius + _seen) % step;
      turn < _seen;
      turn += step
    ) {
      final y = box.center.dy + radius * math.sin(turn);
      final facing = math.cos(turn);
      for (final (at, high, color) in [
        (y, 3.5, CarromColors.wheelGap),
        (y + 3.5 * facing, 1.2, CarromColors.wheelLight),
      ]) {
        canvas.drawRect(
          Rect.fromLTWH(box.left, at, box.width, high * facing),
          Paint()..color = color.withValues(alpha: color.a * facing),
        );
      }
    }
    // Where it stands, at both edges.
    for (final (x, way) in [(box.left, 1), (box.right, -1)]) {
      canvas.drawPath(
        Path()..addPolygon([
          Offset(x, box.center.dy - 4),
          Offset(x + 4 * way, box.center.dy),
          Offset(x, box.center.dy + 4),
        ], true),
        Paint()..color = CarromColors.inlay,
      );
    }
    if (isLight) {
      const shade = CarromColors.slotShade;
      for (final wide in const [2.0, 5.0, 9.0]) {
        canvas.drawRRect(
          slot,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = wide
            ..color = shade.withValues(alpha: shade.a * .3),
        );
      }
    }
    canvas.restore();
    if (isLight) return;
    paintInsetShadow(canvas, slot, Offset.zero, 6, CarromColors.slotShade);
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.rolled != rolled || old.ring != ring || old.isLight != isLight;
}
