import 'package:material_ui/material_ui.dart';

/// CSS `inset 0 Ypx 0 color` on a rounded box: a band [depth] px tall
/// along the top inside edge, following the corners. Flutter's
/// [BoxShadow] has no inset, so it is painted over the box.
class InsetHighlight extends CustomPainter {
  const InsetHighlight({
    required this.radius,
    required this.color,
    this.depth = 2,
  });

  final double radius;
  final Color color;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final band = Path.combine(
      PathOperation.difference,
      Path()..addRRect(box),
      Path()..addRRect(box.shift(Offset(0, depth))),
    );
    canvas.drawPath(band, Paint()..color = color);
  }

  @override
  bool shouldRepaint(InsetHighlight old) =>
      old.radius != radius || old.color != color || old.depth != depth;
}
