import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/die_face.dart';

const _around = 24;

/// The outline of a die of [s] that is turned by [view]: a cube with edges as
/// round as the corners of its faces, drawn without perspective.
Path dieBody(Matrix4 view, double s) {
  final round = DieFacePainter.round * s;
  final to = s / 2 - round;
  final e = view.storage;
  final points = [
    for (final x in [-to, to])
      for (final y in [-to, to])
        for (final z in [-to, to])
          for (var at = 0; at < _around; at++)
            Offset(
                  e[0] * x + e[4] * y + e[8] * z + e[12],
                  e[1] * x + e[5] * y + e[9] * z + e[13],
                ) +
                Offset.fromDirection(at / _around * 2 * math.pi, round),
  ]..sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
  return Path()
    ..addPolygon([..._edgeOf(points), ..._edgeOf(points.reversed)], true);
}

/// How flat a face that is turned by [m] lies, from 0 when it is 20 degrees
/// off to 1.
double flatnessOf(Matrix4 m) =>
    Curves.easeInOut.transform(((m.storage[10] - .94) / .06).clamp(0, 1));

/// Half of the outline round [points], which come from left to right or back.
List<Offset> _edgeOf(Iterable<Offset> points) {
  final edge = <Offset>[];
  for (final point in points) {
    while (edge.length > 1) {
      final a = edge[edge.length - 1] - edge[edge.length - 2];
      final b = point - edge.last;
      if (a.dx * b.dy - a.dy * b.dx > 0) break;
      edge.removeLast();
    }
    edge.add(point);
  }
  return edge;
}
