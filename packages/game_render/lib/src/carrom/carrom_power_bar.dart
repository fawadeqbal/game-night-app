import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/carrom/carrom_controls.dart';

/// The power of a shot: pull the knob down for more, and let go to shoot.
/// Pushed back to the top, nothing happens. It fills for everyone while the
/// shooter pulls.
class CarromPowerBar extends StatefulWidget {
  const CarromPowerBar({
    required this.power,
    required this.label,
    required this.shootLabel,
    this.onPull,
    this.onRelease,
    super.key,
  });

  /// 0 to 1.
  final double power;
  final String label;

  /// What a screen reader calls letting go.
  final String shootLabel;

  /// Null when it isn't theirs to pull.
  final ValueChanged<double>? onPull;

  /// The knob was let go. Null when it was pushed back or the finger was lost.
  final ValueChanged<double?>? onRelease;

  /// Less than this is no shot.
  static const least = .04;

  @override
  State<CarromPowerBar> createState() => _CarromPowerBarState();
}

class _CarromPowerBarState extends State<CarromPowerBar> {
  static const double _knob = 28;
  static const _nudge = Duration(milliseconds: 1600);

  /// A step for who can't pull.
  static const _step = .1;

  int? _finger;
  double _from = 0;
  double _pulled = 0;

  bool get _isMine => widget.onPull != null;

  void _pull(double power) {
    _pulled = power.clamp(0, 1).toDouble();
    widget.onPull?.call(_pulled);
  }

  void _end(PointerEvent event, {required bool isShot}) {
    if (event.pointer != _finger) return;
    setState(() => _finger = null);
    final power = _pulled;
    _pulled = 0;
    widget.onRelease?.call(
      isShot && power >= CarromPowerBar.least ? power : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPulling = _finger != null;
    final power = widget.power;
    return LayoutBuilder(
      builder: (context, box) => Semantics(
        slider: true,
        enabled: _isMine,
        label: widget.label,
        value: '${(power * 100).round()}%',
        increasedValue: '${((power + _step).clamp(0, 1) * 100).round()}%',
        decreasedValue: '${((power - _step).clamp(0, 1) * 100).round()}%',
        onIncrease: _isMine ? () => _pull(power + _step) : null,
        onDecrease: _isMine ? () => _pull(power - _step) : null,
        customSemanticsActions: {
          if (_isMine && power >= CarromPowerBar.least)
            CustomSemanticsAction(label: widget.shootLabel): () =>
                widget.onRelease?.call(power),
        },
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) {
            if (_finger != null || !_isMine) return;
            setState(() => _finger = event.pointer);
            _from = event.localPosition.dy;
            _pull(0);
          },
          onPointerMove: (event) => event.pointer == _finger && _isMine
              ? _pull(
                  (event.localPosition.dy - _from) /
                      math.max(60, box.maxHeight * .9),
                )
              : null,
          onPointerUp: (event) => _end(event, isShot: true),
          onPointerCancel: (event) => _end(event, isShot: false),
          child: SizedBox(
            width: carromTouch,
            child: Center(
              child: SizedBox(
                width: carromControl,
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _PowerPainter(power)),
                    ),
                    Positioned(
                      top: (box.maxHeight - _knob) * power,
                      child: _nudged(
                        isPulling: isPulling,
                        child: Transform.scale(
                          scale: isPulling ? 1.12 : 1,
                          child: Opacity(
                            opacity: _isMine ? 1 : .5,
                            child: CarromKnob(
                              size: _knob,
                              ring: _isMine ? 2 : 0,
                              child: const CustomPaint(
                                size: Size(10, 5),
                                painter: _ArrowPainter(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// It bobs a little while it waits to be pulled.
  Widget _nudged({required bool isPulling, required Widget child}) =>
      !_isMine || isPulling
      ? child
      : Looping(
          period: _nudge,
          builder: (context, turn) => AnimatedBuilder(
            animation: turn,
            child: child,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, 3 - 3 * math.cos(turn.value * 2 * math.pi)),
              child: child,
            ),
          ),
        );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = CarromColors.knobInk,
  );

  @override
  bool shouldRepaint(_ArrowPainter old) => false;
}

class _PowerPainter extends CustomPainter {
  const _PowerPainter(this.power);

  final double power;

  static Paint _colors(Rect box, double alpha) => Paint()
    ..shader = ui.Gradient.linear(
      box.topCenter,
      box.bottomCenter,
      [for (final color in CarromColors.power) color.withValues(alpha: alpha)],
      const [0, .55, 1],
    );

  @override
  void paint(Canvas canvas, Size size) {
    final slot = paintCarromCase(canvas, size);
    final box = slot.outerRect;
    canvas
      ..save()
      ..clipRRect(slot)
      // What pulling it will bring shows faintly all the way down.
      ..drawRect(box, _colors(box, .2));
    if (power > 0) {
      canvas.drawRect(
        Rect.fromLTWH(box.left, box.top, box.width, box.height * power),
        _colors(box, 1),
      );
    }
    for (final part in const [.25, .5, .75]) {
      final y = box.top + box.height * part;
      canvas.drawLine(
        Offset(box.center.dx - 3, y),
        Offset(box.center.dx + 3, y),
        Paint()
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..color = CarromColors.powerMark,
      );
    }
    canvas.restore();
    paintInsetShadow(
      canvas,
      slot,
      const Offset(0, 2),
      6,
      CarromColors.slotShade,
    );
  }

  @override
  bool shouldRepaint(_PowerPainter old) => old.power != power;
}
