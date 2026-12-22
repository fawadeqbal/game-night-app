import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';

/// Draws the shapes an SVG picture is made of, in the picture's own units.
extension ArtCanvas on Canvas {
  void area(String path, Color color) =>
      drawPath(svgPath(path), Paint()..color = color);

  void stroke(
    String path,
    Color color,
    double width, {
    StrokeCap cap = StrokeCap.butt,
  }) => drawPath(svgPath(path), _pen(color, width)..strokeCap = cap);

  void disc(
    double x,
    double y,
    double radius,
    Color color, {
    Color? edge,
    double width = 1,
  }) => oval(x, y, radius, radius, color, edge: edge, width: width);

  void ring(double x, double y, double radius, Color color, double width) =>
      drawCircle(Offset(x, y), radius, _pen(color, width));

  void oval(
    double x,
    double y,
    double rx,
    double ry,
    Color color, {
    Color? edge,
    double width = 1,
  }) {
    final box = Rect.fromCenter(
      center: Offset(x, y),
      width: 2 * rx,
      height: 2 * ry,
    );
    drawOval(box, Paint()..color = color);
    if (edge != null) drawOval(box, _pen(edge, width));
  }

  void box(
    double x,
    double y,
    double width,
    double height,
    Color color, {
    double radius = 0,
  }) => drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, width, height),
      Radius.circular(radius),
    ),
    Paint()..color = color,
  );

  void frame(
    double x,
    double y,
    double width,
    double height,
    Color color,
    double stroke,
  ) => drawRect(Rect.fromLTWH(x, y, width, height), _pen(color, stroke));

  /// Runs [draw] with the canvas moved, turned (in degrees) and scaled.
  void placed(
    void Function() draw, {
    Offset at = Offset.zero,
    double turn = 0,
    Offset around = Offset.zero,
    double size = 1,
  }) {
    save();
    translate(at.dx + around.dx, at.dy + around.dy);
    rotate(turn * math.pi / 180);
    translate(-around.dx, -around.dy);
    scale(size);
    draw();
    restore();
  }
}

Paint _pen(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width;

/// The dashes of a line [dash] long with [gap] between them.
Path dashed(Path path, double dash, double gap) {
  final dashes = Path();
  for (final part in path.computeMetrics()) {
    for (var at = 0.0; at < part.length; at += dash + gap) {
      dashes.addPath(part.extractPath(at, at + dash), Offset.zero);
    }
  }
  return dashes;
}
