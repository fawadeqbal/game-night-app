import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// How round the edges of a die are that is turned, for a die of 1.
const double _edge = .08;

const _around = 24;

/// The outline of a die of [s] that is turned by [view]: a cube with round
/// edges, drawn without perspective.
///
/// A die that lies flat is [flatRound] at its corners, as its face is. Turned
/// it would lose too much of its faces that way, so it is less round then.
/// [flat] is how flat it lies, from 0 to 1.
Path dieBody(
  Matrix4 view,
  double s, {
  required double flat,
  required double flatRound,
}) {
  final round = (_edge + (flatRound - _edge) * flat) * s;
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

/// How flat the side at [m] lies, from 0 when it is 20 degrees off to 1.
double flatnessOf(Matrix4 m) =>
    Curves.easeInOut.transform(((m.storage[10] - .94) / .06).clamp(0, 1));

/// Back faces are hidden (`backface-visibility: hidden`): a face shows
/// when its corners still run clockwise on screen.
bool facesViewer(Matrix4 m, double s) {
  final e = m.storage;
  Offset at(double x, double y) {
    final w = e[3] * x + e[7] * y + e[15];
    return Offset(
      (e[0] * x + e[4] * y + e[12]) / w,
      (e[1] * x + e[5] * y + e[13]) / w,
    );
  }

  final a = at(0, 0);
  final b = at(s, 0);
  final c = at(0, s);
  final cross = (b - a).dx * (c - a).dy - (b - a).dy * (c - a).dx;
  return cross > 1e-6;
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
