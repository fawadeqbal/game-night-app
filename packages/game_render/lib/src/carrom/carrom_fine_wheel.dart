import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/carrom/carrom_controls.dart';

/// A wheel that turns the line a little: a tenth of a degree for a pixel, for
/// the last touch.
class CarromFineWheel extends StatefulWidget {
  const CarromFineWheel({required this.label, required this.onTurn, super.key});

  final String label;

  /// Turns the line by so many degrees, clockwise.
  final ValueChanged<double> onTurn;

  @override
  State<CarromFineWheel> createState() => _CarromFineWheelState();
}

class _CarromFineWheelState extends State<CarromFineWheel> {
  static const _degrees = .1;
  static const _step = .25;

  int? _finger;
  double _rolled = 0;

  void _lift(PointerEvent event) {
    if (event.pointer != _finger) return;
    setState(() => _finger = null);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    slider: true,
    label: widget.label,
    value: '',
    increasedValue: '',
    decreasedValue: '',
    onIncrease: () => widget.onTurn(_step),
    onDecrease: () => widget.onTurn(-_step),
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) =>
          _finger == null ? setState(() => _finger = event.pointer) : null,
      onPointerMove: (event) {
        if (event.pointer != _finger || event.delta.dy == 0) return;
        setState(() => _rolled += event.delta.dy);
        widget.onTurn(event.delta.dy * _degrees);
      },
      onPointerUp: _lift,
      onPointerCancel: _lift,
      child: SizedBox(
        width: carromTouch,
        child: Center(
          child: CustomPaint(
            size: const Size(carromControl, double.infinity),
            painter: _WheelPainter(
              _rolled,
              ring: _finger == null ? null : GameColors.of(context).accent,
            ),
          ),
        ),
      ),
    ),
  );
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter(this.rolled, {this.ring});

  final double rolled;
  final Color? ring;

  static const double _notch = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = paintCarromGroove(canvas, size, CarromColors.wheel);
    if (ring case final ring?) {
      canvas.drawRRect(
        shape.inflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ring,
      );
    }
    canvas
      ..save()
      ..clipRRect(shape);
    for (var y = rolled % _notch - _notch; y < size.height; y += _notch) {
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, 2),
        Paint()..color = CarromColors.wheelNotch,
      );
    }
    canvas.restore();
    for (final way in const [1.0, -1.0]) {
      paintInsetShadow(
        canvas,
        shape,
        Offset(0, 10 * way),
        10,
        CarromColors.grooveShade,
      );
    }
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.rolled != rolled || old.ring != ring;
}
