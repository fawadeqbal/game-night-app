import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/die_face.dart';

/// The round corners of a face, from its middle, for a die of 1.
final _corners = [
  for (final (x, y) in const [(1, 1), (-1, 1), (-1, -1), (1, -1)])
    for (var at = 0; at <= 4; at++)
      Offset(x * _flat, y * _flat) +
          Offset.fromDirection(
            math.atan2(y, x) + (at / 4 - .5) * math.pi / 2,
            DieFacePainter.round,
          ),
];
const double _flat = .5 - DieFacePainter.round;

/// What is between the faces: the outline round all of [sides]. Their
/// corners are round, so without it the table shows through the die where
/// they meet.
Path dieBody(List<Matrix4> sides, double s) {
  final points = [
    for (final side in sides)
      for (final corner in _corners)
        MatrixUtils.transformPoint(side, (corner + const Offset(.5, .5)) * s),
  ]..sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
  return Path()
    ..addPolygon([..._edgeOf(points), ..._edgeOf(points.reversed)], true);
}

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
