import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/carrom/carrom_controls.dart';

/// Draws the bow and shoots, and nothing else: pull the knob down, hold it, and
/// let go. It is the same as Carrom's power bar, only there is one right way:
/// all the way down.
class ArcheryDrawBar extends StatefulWidget {
  const ArcheryDrawBar({
    required this.pull,
    this.onPull,
    this.onLetGo,
    this.onLost,
    this.isNew = false,
    super.key,
  });

  /// How far the string is drawn, 0 to 1. It follows the knob as fast as arms
  /// can.
  final double pull;

  /// Where the knob is, 0 to 1. Null when it isn't theirs to pull.
  final ValueChanged<double>? onPull;

  /// The finger was lifted.
  final VoidCallback? onLetGo;

  /// The finger was lost, such as to a call that came in.
  final VoidCallback? onLost;

  /// Nobody has pulled it in this game yet, so it shows that it can be.
  final bool isNew;

  static const double width = 44;

  /// What a finger can touch of it.
  static const double touch = 72;

  /// As far over the bar as this, a finger still has the knob: it starts at the
  /// very top, and beside it a finger would move the sight.
  static const double spare = 28;

  @override
  State<ArcheryDrawBar> createState() => _ArcheryDrawBarState();
}

class _ArcheryDrawBarState extends State<ArcheryDrawBar> {
  static const double _knob = 48;

  /// A thumb doesn't have to go further than this, however long the bar is.
  static const double _longest = 170;
  static const _nudge = Duration(milliseconds: 1600);

  int? _finger;
  double _from = 0;
  double _at = 0;

  bool get _isMine => widget.onPull != null;

  void _end(PointerEvent event) {
    if (event.pointer != _finger) return;
    setState(() {
      _finger = null;
      _at = 0;
    });
    (event is PointerUpEvent ? widget.onLetGo : widget.onLost)?.call();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final way = box.maxHeight - ArcheryDrawBar.spare - _knob;
      final reach = math.min(way, _longest);
      final isPulling = _finger != null && _isMine;
      return Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          if (_finger != null || !_isMine) return;
          setState(() => _finger = event.pointer);
          _from = event.position.dy;
          widget.onPull!(0);
        },
        onPointerMove: (event) {
          if (event.pointer != _finger || !_isMine) return;
          final at = ((event.position.dy - _from) / reach).clamp(0.0, 1.0);
          setState(() => _at = at);
          widget.onPull!(at);
        },
        onPointerUp: _end,
        onPointerCancel: _end,
        child: Container(
          width: ArcheryDrawBar.touch,
          padding: const EdgeInsets.only(top: ArcheryDrawBar.spare),
          child: Center(
            child: Opacity(
              opacity: _isMine ? 1 : .55,
              child: SizedBox(
                width: ArcheryDrawBar.width,
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _SlotPainter(widget.pull)),
                    ),
                    Positioned(
                      top: way * (isPulling ? _at : widget.pull),
                      child: _nudged(
                        isStill: isPulling || !widget.isNew || !_isMine,
                        child: CarromKnob(
                          size: _knob,
                          ring: _isMine ? 3 : 0,
                          child: const CustomPaint(
                            size: Size(18, 22),
                            painter: _DownPainter(),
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
      );
    },
  );

  Widget _nudged({required bool isStill, required Widget child}) => isStill
      ? child
      : Looping(
          period: _nudge,
          builder: (context, turn) => AnimatedBuilder(
            animation: turn,
            child: child,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, 9 - 9 * math.cos(turn.value * 2 * math.pi)),
              child: child,
            ),
          ),
        );
}

/// Two arrowheads, one under the other.
class _DownPainter extends CustomPainter {
  const _DownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = CarromColors.knobInk;
    for (final top in [size.height * .12, size.height * .5]) {
      canvas.drawPath(
        Path()
          ..moveTo(size.width * .1, top)
          ..lineTo(size.width / 2, top + size.height * .36)
          ..lineTo(size.width * .9, top),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_DownPainter old) => false;
}

class _SlotPainter extends CustomPainter {
  const _SlotPainter(this.pull);

  final double pull;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(box, Radius.circular(size.width / 2));
    canvas.drawRRect(shape, Paint()..color = ArcheryColors.glass);
    final inner = shape.deflate(3);
    final isFull = pull >= 1;
    // There is a hint of it from the start. A browser stands still for a moment
    // when it first meets a kind of drawing, and that isn't while it is pulled.
    final much = pull > 0 ? 1.0 : .01;
    canvas.drawRRect(
      RRect.fromLTRBR(
        inner.left,
        inner.top,
        inner.right,
        inner.top + inner.width + (inner.height - inner.width) * pull,
        inner.tlRadius,
      ),
      Paint()
        ..shader = ui.Gradient.linear(box.topCenter, box.bottomCenter, [
          for (final color
              in isFull ? ArcheryColors.drawnFull : ArcheryColors.drawn)
            color.withValues(alpha: color.a * much),
        ]),
    );
    for (var n = 1; n < 6; n++) {
      final y = size.width / 2 + (size.height - size.width) * n / 6;
      canvas.drawLine(
        Offset(size.width / 2 - 6, y),
        Offset(size.width / 2 + 6, y),
        Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = ArcheryColors.glassLine,
      );
    }
    canvas
      // Where the knob has to go.
      ..drawCircle(
        Offset(size.width / 2, size.height - size.width / 2),
        size.width / 2 - 7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = ArcheryColors.ready.withValues(alpha: pull >= 1 ? 1 : .75),
      )
      ..drawRRect(
        shape.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ArcheryColors.glassLine,
      );
  }

  @override
  bool shouldRepaint(_SlotPainter old) => old.pull != pull;
}
