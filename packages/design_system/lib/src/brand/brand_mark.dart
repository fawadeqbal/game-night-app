import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/brand/logo_color.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';

/// `img/brand/mark.svg`: the die in front of the moon, in the
/// colour the player chose.
class BrandMark extends StatelessWidget {
  const BrandMark({this.size = 40, this.color, super.key});

  final double size;

  /// Instead of the player's own.
  final LogoColor? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(color ?? WornLogo.of(context)),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);

  final LogoColor color;

  static const _face = Color(0xFFFFFAF0);
  static const _edge = Color(0xFFE9D8C0);
  static const _pip = Color(0xFF2A1418);
  static const _shadow = Color(0x38000000);

  static const _stars = [
    'M150 100 Q156.4 113.6 170 120 Q156.4 126.4 150 140 '
        'Q143.6 126.4 130 120 Q143.6 113.6 150 100Z',
    'M108 185 Q111.52 192.48 119 196 Q111.52 199.52 108 207 '
        'Q104.48 199.52 97 196 Q104.48 192.48 108 185Z',
    'M420 359 Q424.16 367.84 433 372 Q424.16 376.16 420 385 '
        'Q415.84 376.16 407 372 Q415.84 367.84 420 359Z',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    Paint fill(Color color) => Paint()..color = color;
    Path circle(double x, double y, double r) =>
        Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
    canvas
      ..scale(size.width / 380, size.height / 380)
      ..translate(-72, -72)
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          circle(318, 196, 132),
          circle(376, 150, 112),
        ),
        fill(color.moon),
      );
    for (final star in _stars) {
      canvas.drawPath(svgPath(star), fill(_face));
    }
    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(236, 430), width: 236, height: 32),
        fill(_shadow),
      )
      ..translate(232, 300)
      ..rotate(-9 * math.pi / 180)
      ..translate(-232, -300);
    for (final (top, color) in [(200.24, _edge), (184.0, _face)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(116, top, 232, 232),
          const Radius.circular(51.04),
        ),
        fill(color),
      );
    }
    for (final x in [169.4, 294.6]) {
      for (final y in [237.4, 362.6]) {
        canvas.drawPath(circle(x, y, 19.72), fill(_pip));
      }
    }
    canvas.drawPath(circle(232, 300, 19.72), fill(color.dot));
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}
