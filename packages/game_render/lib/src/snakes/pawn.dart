import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';

Color _shade(Color color, double amount) => amount < 0
    ? Color.lerp(color, SnakesColors.dark, -amount)!
    : Color.lerp(color, SnakesColors.light, amount)!;

const _base =
    'M5 52.5v-3.2c0-2.4 6.7-4.3 15-4.3s15 1.9 15 4.3v3.2c0 2.4-6.7 4.3-15 4.3'
    'S5 54.9 5 52.5z';
const _body =
    'M10 49.6c1.6-7.5 5-11.5 6.1-19.2h7.8c1.1 7.7 4.5 11.7 6.1 19.2-2.4 1.5-6.1 '
    '2.4-10 2.4s-7.6-.9-10-2.4z';
const _collar =
    'M11.3 30.6c0-1.7 3.9-3 8.7-3s8.7 1.3 8.7 3v.8c0 1.7-3.9 3-8.7 3'
    's-8.7-1.3-8.7-3z';
const _headCentre = Offset(20, 17);
const _headRadius = 11.3;

Rect _oval(double x, double y, double rx, double ry) =>
    Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2);

/// A turned wooden pawn, lit from the top left.
class PawnPainter extends CustomPainter {
  const PawnPainter(this.color);

  final Color color;

  /// The picture's own size.
  static const art = Size(40, 60);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / art.width);
    final deep = _shade(color, -.55);
    final light = _shade(color, .45);
    final middle = _shade(color, -.25);
    Paint turned(Path path) {
      final box = path.getBounds();
      return Paint()
        ..shader = ui.Gradient.linear(
          box.topLeft,
          box.topRight,
          [deep, color, light, color, deep],
          const [0, .22, .36, .55, 1],
        );
    }

    Paint top(Rect box, [double alpha = 1]) => Paint()
      ..color = SnakesColors.dark.withValues(alpha: alpha)
      ..shader = ui.Gradient.linear(box.topLeft, box.bottomLeft, [
        light,
        middle,
      ]);
    void glint(
      double x,
      double y,
      double rx,
      double ry,
      double turn,
      double a,
    ) {
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(turn * math.pi / 180)
        ..drawOval(
          _oval(0, 0, rx, ry),
          Paint()..color = SnakesColors.light.withValues(alpha: a),
        )
        ..restore();
    }

    final whole = Path()
      ..addPath(svgPath(_base), Offset.zero)
      ..addPath(svgPath(_body), Offset.zero)
      ..addPath(svgPath(_collar), Offset.zero)
      ..addOval(Rect.fromCircle(center: _headCentre, radius: _headRadius));
    final head = Rect.fromCircle(center: _headCentre, radius: _headRadius);
    final baseTop = _oval(20, 49.3, 15, 4.3);
    final collarTop = _oval(20, 30.4, 8.7, 2.6);
    canvas
      ..drawPath(
        whole.shift(const Offset(0, 1.5)),
        Paint()
          ..color = SnakesColors.dark.withValues(alpha: .5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
      )
      ..drawPath(svgPath(_base), turned(svgPath(_base)))
      ..drawOval(baseTop, top(baseTop))
      ..drawPath(svgPath(_body), turned(svgPath(_body)))
      ..drawPath(svgPath(_collar), turned(svgPath(_collar)))
      ..drawOval(collarTop, top(collarTop, .9))
      ..drawOval(
        head,
        Paint()
          ..shader = ui.Gradient.radial(
            head.topLeft + Offset(head.width * .36, head.height * .32),
            head.width * .75,
            [light, color, middle, deep],
            const [0, .45, .85, 1],
          ),
      );
    glint(15.8, 11.8, 4.3, 2.9, -28, .75);
    glint(25.5, 23.5, 4, 1.6, -38, .18);
    canvas.drawPath(
      Path()
        ..moveTo(13, 39.5)
        ..relativeCubicTo(.6, -2.6, 1.6, -5, 2.3, -7.6),
      Paint()
        ..color = SnakesColors.light.withValues(alpha: .45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(PawnPainter old) => old.color != color;
}

/// The same pawn, flat, on its player's card: a dark coin in the pawn's
/// colour. Your own has a white edge.
class PawnBadge extends StatelessWidget {
  const PawnBadge(this.color, {this.isMine = false, super.key});

  final Color color;
  final bool isMine;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(isMine ? 22 : 20),
    painter: _BadgePainter(color, isMine: isMine),
  );
}

class _BadgePainter extends CustomPainter {
  const _BadgePainter(this.color, {required this.isMine});

  final Color color;
  final bool isMine;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final radius = size.width / 2;
    void disc(double radius, Color color) =>
        canvas.drawCircle(middle, radius, Paint()..color = color);
    if (isMine) disc(radius + 4, color);
    disc(radius + 2, isMine ? SnakesColors.light : color);
    disc(radius, SnakesColors.badge);
    const height = 17.0;
    const scale = height / 60;
    canvas
      ..translate(middle.dx - 20 * scale, middle.dy - height / 2 - .5)
      ..scale(scale)
      ..drawPath(
        Path()
          ..addPath(svgPath(_base), Offset.zero)
          ..addPath(svgPath(_body), Offset.zero)
          ..addPath(svgPath(_collar), Offset.zero)
          ..addOval(Rect.fromCircle(center: _headCentre, radius: _headRadius)),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.color != color || old.isMine != isMine;
}
