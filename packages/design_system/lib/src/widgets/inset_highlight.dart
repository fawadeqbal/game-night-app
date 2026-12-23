import 'package:gn_design_system/src/tokens/kept_paths.dart';
import 'package:material_ui/material_ui.dart';

/// CSS `inset 0 Ypx 0 color` on a rounded box: a band [depth] px tall
/// along the top inside edge, following the corners. Flutter's
/// [BoxShadow] has no inset, so it is painted over the box.
class InsetHighlight extends CustomPainter {
  const InsetHighlight({
    required this.radius,
    required this.color,
    this.depth = 2,
    this.inset = 0,
  });

  final double radius;
  final Color color;
  final double depth;

  /// How far in from the edge, such as inside a border.
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(inset);
    final band = KeptPaths.of(
      (InsetHighlight, box, depth),
      () => Path.combine(
        PathOperation.difference,
        Path()..addRRect(box),
        Path()..addRRect(box.shift(Offset(0, depth))),
      ),
    );
    canvas.drawPath(band, Paint()..color = color);
  }

  @override
  bool shouldRepaint(InsetHighlight old) =>
      old.radius != radius ||
      old.color != color ||
      old.depth != depth ||
      old.inset != inset;
}

/// [InsetHighlight] as a decoration, for [Container.foregroundDecoration].
/// With [topOnly] just the top corners are rounded.
class InsetShine extends Decoration {
  const InsetShine({
    required this.radius,
    required this.color,
    this.depth = 1,
    this.topOnly = false,
  });

  final double radius;
  final Color color;
  final double depth;
  final bool topOnly;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _ShinePainter(this);
}

class _ShinePainter extends BoxPainter {
  _ShinePainter(this.shine);

  final InsetShine shine;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    // Square bottom corners: painted on a taller box, so the round ones
    // fall outside the clip.
    final extra = shine.topOnly ? shine.radius * 2 : 0.0;
    canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..clipRect(Offset.zero & size);
    InsetHighlight(
      radius: shine.radius,
      color: shine.color,
      depth: shine.depth,
    ).paint(canvas, Size(size.width, size.height + extra));
    canvas.restore();
  }
}
