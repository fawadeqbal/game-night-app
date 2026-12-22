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
  static final _whole = _bed.inflate(carromFrame);

  static Paint _pen(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color;

  static Paint _across(Rect box, List<Color> colors, double middle) => Paint()
    ..shader = ui.Gradient.linear(box.topLeft, box.bottomRight, colors, [
      0,
      middle,
      1,
    ]);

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
      ..translate(carromFrame, carromFrame)
      ..drawRRect(
        RRect.fromRectAndRadius(_whole, const Radius.circular(38)),
        _across(_whole, CarromColors.frame, .5),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(_bed.inflate(8), const Radius.circular(4)),
        Paint()..color = CarromColors.frameInner,
      )
      ..drawRect(_bed, _across(_bed, CarromColors.surface, .55));
    if (grain case final grain?) {
      canvas
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(_whole, const Radius.circular(38)))
        ..drawImageRect(
          grain,
          Offset.zero & Size(grain.width.toDouble(), grain.height.toDouble()),
          _whole,
          Paint()..filterQuality = FilterQuality.medium,
        )
        ..restore();
    }
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(_bed.inflate(50), const Radius.circular(32)),
        _pen(CarromColors.frameLine, 3),
      )
      ..drawRect(
        _bed,
        _pen(CarromColors.surfaceEdge, 16)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    for (var side = 0; side < 4; side++) {
      canvas
        ..save()
        ..translate(_middle.dx, _middle.dy)
        ..rotate(side * math.pi / 2)
        ..translate(-_middle.dx, -_middle.dy);
      _paintSide(canvas);
      canvas.restore();
    }
    _paintRose(canvas);
    for (final (x, y) in CarromBoard.pockets) {
      _paintPocket(canvas, Offset(x, y));
    }
    canvas
      ..drawRect(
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
      )
      ..restore();
  }

  /// The double baseline with its red circles, and the arrow to the corner.
  static void _paintSide(Canvas canvas) {
    const start = CarromBoard.baselineStart;
    const end = CarromBoard.baselineEnd;
    const y = CarromBoard.baseline;
    const half = CarromBoard.circleRadius;
    final thick = _pen(CarromColors.line, 3.2);
    final thin = _pen(CarromColors.line.withValues(alpha: .55), 1.2);
    for (final (at, pen) in [
      (y - half, thick),
      (y + half, thick),
      (y - half + 6, thin),
      (y + half - 6, thin),
    ]) {
      canvas.drawLine(Offset(start, at), Offset(end, at), pen);
    }
    for (final x in [start, end]) {
      canvas
        ..drawCircle(Offset(x, y), half, _pen(CarromColors.line, 3))
        ..drawCircle(Offset(x, y), 22, Paint()..color = CarromColors.circle);
    }
    canvas.drawPath(
      Path()
        ..moveTo(128, 872)
        ..lineTo(318, 682)
        ..moveTo(135, 845)
        ..lineTo(128, 872)
        ..lineTo(155, 865)
        ..moveTo(300, 664)
        ..arcToPoint(
          const Offset(336, 700),
          radius: const Radius.circular(26),
          largeArc: true,
        ),
      _pen(CarromColors.line, 3)..strokeCap = StrokeCap.round,
    );
  }

  /// The middle: two rings and a star of eight.
  static void _paintRose(Canvas canvas) {
    canvas
      ..drawCircle(_middle, 172, _pen(CarromColors.line, 3))
      ..drawCircle(
        _middle,
        164,
        _pen(CarromColors.line.withValues(alpha: .6), 1.2),
      );
    Offset out(double turn, double reach) =>
        _middle + Offset.fromDirection(turn, reach);
    for (var at = 0; at < 8; at++) {
      final turn = at * math.pi / 4;
      final petal = Path()
        ..addPolygon([
          out(turn, 150),
          out(turn + math.pi / 8, 62),
          _middle,
          out(turn - math.pi / 8, 62),
        ], true);
      canvas
        ..drawPath(
          petal,
          Paint()
            ..color = at.isOdd ? CarromColors.starRed : CarromColors.starDark,
        )
        ..drawPath(
          petal,
          _pen(CarromColors.line, 1.6)..strokeJoin = StrokeJoin.round,
        );
    }
    canvas
      ..drawCircle(_middle, 34, _pen(CarromColors.line, 3))
      ..drawCircle(_middle, 25, Paint()..color = CarromColors.circle);
  }

  static void _paintPocket(Canvas canvas, Offset at) {
    const r = CarromBoard.pocketRadius;
    canvas
      ..drawCircle(at, r + 5, Paint()..color = CarromColors.pocketRim)
      ..drawCircle(
        at,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            at + const Offset(.1, .2) * r,
            1.2 * r,
            CarromColors.pocket,
            const [0, .75, 1],
          ),
      )
      ..drawCircle(at, r, _pen(CarromColors.pocketLine, 2))
      ..drawPath(
        Path()
          ..moveTo(at.dx - r * .8, at.dy + r * .45)
          ..arcToPoint(
            at + const Offset(.8, .45) * r,
            radius: const Radius.circular(r * .92),
            clockwise: false,
          ),
        _pen(CarromColors.pocketShine, 2),
      );
  }

  @override
  bool shouldRepaint(CarromBoardPainter old) =>
      old.grain != grain || old.picture != picture;
}
