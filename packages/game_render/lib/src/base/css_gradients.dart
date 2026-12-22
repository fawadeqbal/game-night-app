import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// A CSS gradient line at [degrees] through [box]: where it starts and which
/// way it goes, one pixel long.
(Offset, Offset) cssLine(Rect box, double degrees) {
  final turn = degrees * math.pi / 180;
  final way = Offset(math.sin(turn), -math.cos(turn));
  final length = box.width * way.dx.abs() + box.height * way.dy.abs();
  return (box.center - way * (length / 2), way);
}

/// Hard bands that repeat across [box]: each colour with where it ends, in
/// pixels.
Shader cssBands(Rect box, double degrees, List<(Color, double)> bands) {
  final (from, way) = cssLine(box, degrees);
  final whole = bands.last.$2;
  return ui.Gradient.linear(
    from,
    from + way * whole,
    [
      for (final (color, _) in bands) ...[color, color],
    ],
    [
      for (final (at, (_, end)) in bands.indexed) ...[
        at == 0 ? 0 : bands[at - 1].$2 / whole,
        end / whole,
      ],
    ],
    TileMode.repeated,
  );
}

/// Darker toward the edges of [size]: clear until [from] of an oval round its
/// middle. The oval's [radius] is in shares of the box.
void paintVignette(
  Canvas canvas,
  Size size, {
  required Size radius,
  required Color color,
  required double from,
}) {
  canvas
    ..save()
    ..translate(size.width / 2, size.height / 2)
    ..scale(size.width * radius.width, size.height * radius.height)
    ..drawRect(
      Rect.fromCircle(center: Offset.zero, radius: 1),
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [color.withValues(alpha: 0), color],
          [from, 1],
        ),
    )
    ..restore();
}
