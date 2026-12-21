import 'dart:ui';

/// Paints one CSS `radial-gradient(X% Y% at CX% CY%, color, transparent
/// REACH%)` over a box of [size]. [radius] and [center] are fractions of the
/// box. It fades to the same colour at zero alpha, as CSS's premultiplied
/// blend does, so it never turns grey.
void paintGlow(
  Canvas canvas,
  Size size, {
  required Offset center,
  required Size radius,
  required Color color,
  required double reach,
}) {
  final unit = Rect.fromCircle(center: Offset.zero, radius: 1);
  canvas
    ..save()
    ..clipRect(Offset.zero & size)
    ..translate(size.width * center.dx, size.height * center.dy)
    ..scale(size.width * radius.width, size.height * radius.height)
    ..drawOval(
      unit,
      Paint()
        ..shader = Gradient.radial(
          Offset.zero,
          1,
          [color, color.withValues(alpha: 0)],
          [0, reach],
        ),
    )
    ..restore();
}
