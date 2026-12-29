import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The width of the wooden frame, in board units.
const double carromFrame = 58;

/// The board with its frame, in board units.
const double carromUnits = CarromBoard.size + 2 * carromFrame;

const Offset _middle = Offset(CarromBoard.middle, CarromBoard.middle);

/// The empty board. It looks the same from all four sides, and its light is
/// always from the top left of the screen.
class CarromBoardPainter extends CustomPainter {
  const CarromBoardPainter(this.grain, {this.picture});

  /// Null until it is read.
  final ui.Image? grain;

  /// Of a premium board, frame and all. Drawn instead of the wooden one.
  final ui.Image? picture;

  static const _bed = Rect.fromLTWH(0, 0, CarromBoard.size, CarromBoard.size);

  static Paint _pen(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color;

  static Paint _across(Offset from, Offset to, List<Color> colors, double at) =>
      Paint()..shader = ui.Gradient.linear(from, to, colors, [0, at, 1]);

  /// The edge of the bed, so much further out.
  static RRect _round(double out, double radius) =>
      RRect.fromRectAndRadius(_bed.inflate(out), Radius.circular(radius));

  /// Paints each side as if it were at the top (0) or bottom, with the clock.
  static void _onEachSide(Canvas canvas, void Function(int side) paint) {
    for (var side = 0; side < 4; side++) {
      canvas
        ..save()
        ..translate(_middle.dx, _middle.dy)
        ..rotate(side * math.pi / 2)
        ..translate(-_middle.dx, -_middle.dy);
      paint(side);
      canvas.restore();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (picture case final picture?) {
      canvas.drawImageRect(
        picture,
        wholeOf(picture),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      );
      return;
    }
    canvas
      ..save()
      ..scale(size.width / carromUnits)
      ..translate(carromFrame, carromFrame);
    _paintFrame(canvas);
    _paintBed(canvas);
    _onEachSide(canvas, (_) => _paintSide(canvas));
    _paintRose(canvas);
    _paintLight(canvas);
    for (final (x, y) in CarromBoard.pockets) {
      _paintPocket(canvas, Offset(x, y));
    }
    canvas.restore();
  }

  /// Four rails that meet in the corners, a brass line let into them, and the
  /// cushion.
  void _paintFrame(Canvas canvas) {
    const size = CarromBoard.size;
    final whole = _round(carromFrame, 38);
    canvas
      ..save()
      ..clipRRect(whole);
    _onEachSide(canvas, (side) {
      final rail = Path()
        ..addPolygon(const [
          Offset(-carromFrame, -carromFrame),
          Offset(size + carromFrame, -carromFrame),
          Offset(size, 0),
          Offset.zero,
        ], true);
      canvas.drawPath(
        rail,
        // Its neighbours meet it without a gap.
        _across(
          const Offset(0, -carromFrame),
          Offset.zero,
          CarromColors.rails[side],
          .45,
        )..isAntiAlias = false,
      );
      if (grain case final grain?) {
        // The left end of the picture is a rail that stands, so it is turned
        // to lie along this one.
        const wide = carromFrame - 8;
        final scale = grain.width / carromUnits;
        canvas
          ..save()
          ..clipPath(rail)
          ..translate(_middle.dx, _middle.dy)
          ..rotate(math.pi / 2)
          ..translate(-_middle.dx, -_middle.dy)
          ..drawImageRect(
            grain,
            Rect.fromLTWH(0, 0, wide * scale, grain.height.toDouble()),
            const Rect.fromLTWH(
              -carromFrame,
              -carromFrame,
              carromFrame,
              carromUnits,
            ),
            Paint()..filterQuality = FilterQuality.medium,
          )
          ..restore();
      }
    });
    _onEachSide(
      canvas,
      (_) => canvas.drawLine(
        const Offset(-carromFrame, -carromFrame),
        Offset.zero,
        _pen(CarromColors.railJoint, 2.4),
      ),
    );
    canvas
      ..restore()
      ..drawRRect(
        _round(carromFrame - 1.5, 36.5),
        _pen(CarromColors.railEdge, 3),
      )
      ..drawRRect(_round(36, 20), _pen(CarromColors.inlayGroove, 7))
      ..drawRRect(_round(36, 20), _pen(CarromColors.inlay, 3.4))
      ..drawRRect(_round(15, 7), Paint()..color = CarromColors.cushionEdge)
      ..drawRRect(
        _round(13, 6),
        _across(_bed.topLeft, _bed.bottomRight, CarromColors.cushion, .5),
      )
      ..drawRect(_bed.inflate(3), Paint()..color = CarromColors.cushionEdge);
  }

  void _paintBed(Canvas canvas) {
    canvas.drawRect(
      _bed,
      _across(_bed.topLeft, _bed.bottomRight, CarromColors.surface, .55),
    );
    if (grain case final grain?) {
      final scale = grain.width / carromUnits;
      canvas.drawImageRect(
        grain,
        const Offset(carromFrame, carromFrame) * scale & _bed.size * scale,
        _bed,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = CarromColors.bedGrain,
      );
    }
  }

  /// The lamp, and the shadow of the cushion: a long one at the top and the
  /// left. What lies at the bed's very edge stays sharp, because that is where
  /// a shot bounces.
  static void _paintLight(Canvas canvas) {
    canvas.drawRect(
      _bed,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(300, 220),
          CarromBoard.size,
          const [
            CarromColors.lampNear,
            CarromColors.lampNone,
            CarromColors.lampFar,
          ],
          const [0, .5, 1],
        ),
    );
    for (final (from, to, color) in [
      (_bed.topLeft, const Offset(0, 26), CarromColors.cushionShadow),
      (_bed.topLeft, const Offset(26, 0), CarromColors.cushionShadow),
      (_bed.bottomLeft, const Offset(0, -9), CarromColors.cushionFoot),
      (_bed.topRight, const Offset(-9, 0), CarromColors.cushionFoot),
    ]) {
      canvas.drawRect(
        _bed,
        _across(from, from + to, [
          color,
          color.withValues(alpha: color.a / 3),
          color.withValues(alpha: 0),
        ], .4),
      );
    }
  }

  static void _paintCircle(Canvas canvas, Offset at, double radius) => canvas
    ..drawCircle(at, radius, Paint()..color = CarromColors.circle)
    ..drawCircle(at, radius, _pen(CarromColors.circleEdge, 1.6));

  /// The double baseline with its red circles, and the arrow to the corner.
  static void _paintSide(Canvas canvas) {
    const start = CarromBoard.baselineStart;
    const end = CarromBoard.baselineEnd;
    const y = CarromBoard.baseline;
    const half = CarromBoard.circleRadius;
    final thick = _pen(CarromColors.line, 3.4);
    final thin = _pen(CarromColors.line.withValues(alpha: .55), 1.4);
    for (final (at, pen) in [
      (y - half, thick),
      (y + half, thick),
      (y - half + 7, thin),
      (y + half - 7, thin),
    ]) {
      canvas.drawLine(Offset(start, at), Offset(end, at), pen);
    }
    for (final x in [start, end]) {
      final at = Offset(x, y);
      canvas
        ..drawCircle(at, half, Paint()..color = CarromColors.circleBed)
        ..drawCircle(at, half, thick);
      _paintCircle(canvas, at, 22);
    }
    final ink = Paint()..color = CarromColors.line;
    canvas
      ..drawPath(
        Path()
          ..moveTo(133, 867)
          ..lineTo(318, 682)
          ..moveTo(300, 664)
          ..arcToPoint(
            const Offset(336, 700),
            radius: const Radius.circular(26),
            largeArc: true,
          ),
        _pen(CarromColors.line, 3)..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        Path()..addPolygon(const [
          Offset(118, 882),
          Offset(129, 845),
          Offset(136, 864),
          Offset(155, 871),
        ], true),
        ink,
      )
      ..drawCircle(const Offset(318, 682), 5, ink);
  }

  /// The middle: two rings and a star of eight, its four long points on top.
  static void _paintRose(Canvas canvas) {
    canvas
      ..drawCircle(_middle, 172, _pen(CarromColors.line, 3.4))
      ..drawCircle(
        _middle,
        163,
        _pen(CarromColors.line.withValues(alpha: .6), 1.4),
      );
    Offset out(double turn, double reach) =>
        _middle + Offset.fromDirection(turn, reach);
    final edge = _pen(CarromColors.line.withValues(alpha: .8), 1.6)
      ..strokeJoin = StrokeJoin.round;
    for (final (first, reach, colors) in const [
      (1, 128.0, CarromColors.starDark),
      (0, 150.0, CarromColors.starRed),
    ]) {
      for (var at = first; at < 8; at += 2) {
        final turn = at * math.pi / 4;
        final tip = out(turn, reach);
        final before = out(turn - math.pi / 8, 62);
        final after = out(turn + math.pi / 8, 62);
        canvas
          ..drawPath(
            Path()..addPolygon([tip, before, _middle], true),
            Paint()..color = colors.first,
          )
          ..drawPath(
            Path()..addPolygon([tip, after, _middle], true),
            Paint()..color = colors.last,
          )
          ..drawPath(
            Path()..addPolygon([tip, after, _middle, before], true),
            edge,
          );
      }
    }
    canvas
      ..drawCircle(_middle, 34, Paint()..color = CarromColors.circleBed)
      ..drawCircle(_middle, 34, _pen(CarromColors.line, 3.4));
    _paintCircle(canvas, _middle, 25);
  }

  /// A hole as big as the one that things fall into, with a rim that catches
  /// the light on its far side.
  static void _paintPocket(Canvas canvas, Offset at) {
    const r = CarromBoard.pocketRadius;
    final corner = Rect.fromPoints(
      at,
      Offset(
        at.dx < _middle.dx ? 0 : CarromBoard.size,
        at.dy < _middle.dy ? 0 : CarromBoard.size,
      ),
    );
    canvas
      ..drawRect(corner, Paint()..color = CarromColors.cushionEdge)
      ..drawCircle(at, r + 6, Paint()..color = CarromColors.pocketEdge)
      ..drawCircle(
        at,
        r + 4,
        _across(
          at - const Offset(r, r),
          at + const Offset(r, r),
          CarromColors.pocketRim,
          .5,
        ),
      )
      ..drawCircle(
        at,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            at - const Offset(.18, .22) * r,
            1.25 * r,
            CarromColors.pocket,
            const [0, .7, 1],
          ),
      );
  }

  @override
  bool shouldRepaint(CarromBoardPainter old) =>
      old.grain != grain || old.picture != picture;
}
