import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/snakes/board_geometry.dart';
import 'package:gn_game_render/src/snakes/snake_painter.dart';

/// How far each rail is from the middle, and how far it sticks out.
const double _half = 21;
const double _ends = 16;

/// One ladder from the square [foot] to the square [top], in board units.
void paintLadder(Canvas canvas, int foot, int top) {
  final from = centreOf(foot);
  final way = centreOf(top) - from;
  final length = way.distance;
  final along = way / length;
  final across = Offset(-along.dy, along.dx);
  Offset at(double far, double side) => from + along * far + across * side;

  final steps = math.max(2, (length + _ends) ~/ 34);
  final rungs = [
    for (var step = 0; step <= steps; step++)
      () {
        final far = (step + .5) / (steps + 1) * (length + 2 * _ends) - _ends;
        return (at(far, -_half), at(far, _half));
      }(),
  ];
  final rails = [
    for (final side in const [-_half, _half])
      (at(-_ends, side), at(length + _ends, side)),
  ];

  void draw(
    List<(Offset, Offset)> lines,
    Paint paint,
    double width, [
    Offset shift = Offset.zero,
  ]) {
    paint
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in lines) {
      canvas.drawLine(a + shift, b + shift, paint);
    }
  }

  Paint ink(Color color) => Paint()..color = color;
  final shade = ink(SnakesColors.shadow)..maskFilter = shadowPaint.maskFilter;
  draw(rungs, shade, 7.5, shadowShift);
  draw(rails, shade, 12, shadowShift);
  draw(rungs, ink(SnakesColors.rung), 7.5);
  draw(rungs, ink(SnakesColors.rungLight), 2.4, const Offset(0, -1.6));
  for (final rail in rails) {
    draw([rail], ink(SnakesColors.railEdge), 12);
    final wood = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: SnakesColors.wood,
      ).createShader(Rect.fromPoints(rail.$1, rail.$2));
    draw([rail], wood, 8.5);
    draw(
      [rail],
      ink(SnakesColors.railLight),
      2.2,
      across * -2 + const Offset(0, -1),
    );
  }
}
