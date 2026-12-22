import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/snakes/board_geometry.dart';

const _light = SnakesColors.light;
const _dark = SnakesColors.dark;
const _soft = MaskFilter.blur(BlurStyle.normal, 2.4);

/// The head, along the x axis with the neck at 0.
const double _w = SnakeShape.width * .9;
const double _long = _w * 1.95;
const double _high = _w * 1.3;

/// What lies on the board throws this shadow.
const shadowShift = Offset(5, 9);
final shadowPaint = Paint()
  ..color = SnakesColors.shadow
  ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

Paint _pen(Color color, double width, {StrokeCap cap = StrokeCap.butt}) =>
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = cap
      ..strokeJoin = StrokeJoin.round;

void _toHead(Canvas canvas, SnakeShape snake) => canvas
  ..translate(snake.spine[0].dx, snake.spine[0].dy)
  ..rotate(snake.gaze)
  ..translate(-_w / 2, 0);

/// One snake, in board units.
void paintSnake(Canvas canvas, SnakeShape snake) {
  final skin = SnakesColors.skins[snake.index % SnakesColors.skins.length];
  final body = snake.strip(-1, 1);
  canvas
    ..drawPath(body.shift(shadowShift), shadowPaint)
    ..drawPath(body, Paint()..color = skin.body)
    ..drawPath(
      snake.strip(.55, .95),
      Paint()..color = skin.belly.withValues(alpha: .45),
    )
    ..drawPath(body, _scales(1));
  for (final mark in snake.marks) {
    canvas
      ..save()
      ..translate(mark.at.dx, mark.at.dy)
      ..rotate(mark.turn);
    final blotch = _blotch(mark.length, mark.width);
    canvas
      ..drawPath(blotch, Paint()..color = skin.marks.withValues(alpha: .7))
      ..drawPath(blotch, _pen(skin.belly.withValues(alpha: .385), 1.6))
      ..restore();
  }
  canvas
    ..drawPath(
      snake.strip(.3, 1.05),
      Paint()
        ..color = _dark.withValues(alpha: .32)
        ..maskFilter = _soft,
    )
    ..drawPath(
      snake.strip(-.78, -.18),
      Paint()
        ..color = _light.withValues(alpha: .2)
        ..maskFilter = _soft,
    )
    ..drawPath(body, _pen(skin.marks.withValues(alpha: .9), 2.2))
    ..save();
  _toHead(canvas, snake);
  _paintHead(canvas, skin);
  canvas.restore();
}

Path _blotch(double long, double high) => Path()
  ..moveTo(-long, 0)
  ..cubicTo(-long * .7, -high * 1.05, long * .7, -high * 1.05, long, 0)
  ..cubicTo(long * .6, high * .95, -long * .6, high * .95, -long, 0)
  ..close();

void _paintHead(Canvas canvas, SnakeSkin skin) {
  final head = Path()
    ..moveTo(0, -_w * .34)
    ..cubicTo(
      _long * .15,
      -_high * .55,
      _long * .35,
      -_high * .62,
      _long * .55,
      -_high * .56,
    )
    ..cubicTo(_long * .8, -_high * .46, _long, -_high * .26, _long * 1.03, 0)
    ..cubicTo(
      _long,
      _high * .26,
      _long * .8,
      _high * .46,
      _long * .55,
      _high * .56,
    )
    ..cubicTo(_long * .35, _high * .62, _long * .15, _high * .55, 0, _w * .34)
    ..close();
  final pattern = Path()
    ..moveTo(_long * .1, -_high * .32)
    ..quadraticBezierTo(_long * .45, -_high * .05, _long * .82, -_high * .06)
    ..quadraticBezierTo(_long * .45, _high * .05, _long * .1, _high * .32)
    ..quadraticBezierTo(_long * .3, 0, _long * .1, -_high * .32)
    ..close();
  canvas
    ..drawPath(head.shift(shadowShift), shadowPaint)
    ..drawPath(head, Paint()..color = skin.body)
    ..drawPath(head, _scales(.8))
    ..drawPath(pattern, Paint()..color = skin.marks.withValues(alpha: .55))
    ..drawPath(
      head,
      Paint()
        ..shader = glowIn(
          head.getBounds(),
          const Offset(.5, .35),
          .7,
          [
            _light.withValues(alpha: .35),
            _light.withValues(alpha: 0),
            _dark.withValues(alpha: .35),
          ],
          const [0, .55, 1],
        ),
    )
    ..drawPath(head, _pen(skin.marks, 2.2));
  for (final side in const [-1.0, 1.0]) {
    _paintEye(canvas, skin, side);
    canvas.drawOval(
      _oval(_long * .93, side * _high * .12, 2, 1.4),
      Paint()..color = SnakesColors.nostril,
    );
  }
}

void _paintEye(Canvas canvas, SnakeSkin skin, double side) {
  final ball = _oval(0, 0, _w * .16, _w * .135);
  canvas
    ..save()
    ..translate(_long * .64, side * _high * .41)
    ..drawOval(_oval(0, 0, _w * .2, _w * .17), Paint()..color = skin.marks)
    ..drawOval(
      ball,
      Paint()
        ..shader = glowIn(
          ball,
          const Offset(.4, .35),
          .7,
          [SnakesColors.eyeLight, skin.eye, SnakesColors.eyeEdge],
          const [0, .45, 1],
        ),
    )
    ..drawOval(
      _oval(0, 0, _w * .035, _w * .12),
      Paint()..color = SnakesColors.pupil,
    )
    ..drawOval(
      _oval(-_w * .06, -side * _w * .05, _w * .05, _w * .035),
      Paint()..color = _light.withValues(alpha: .85),
    )
    ..restore()
    ..drawPath(
      Path()
        ..moveTo(_long * .5, side * _high * .3)
        ..quadraticBezierTo(
          _long * .64,
          side * _high * .18,
          _long * .8,
          side * _high * .3,
        ),
      _pen(skin.marks.withValues(alpha: .7), _w * .07, cap: StrokeCap.round),
    );
}

/// The tongue, [out] of the way out of the mouth, 0 to 1.
void paintTongue(Canvas canvas, SnakeShape snake, double out) {
  if (out <= 0) return;
  canvas.save();
  _toHead(canvas, snake);
  canvas
    ..translate(_long, 0)
    ..scale(out, 1)
    ..drawPath(
      Path()
        ..lineTo(_long * .34, 0)
        ..quadraticBezierTo(_long * .42, -_w * .06, _long * .5, -_w * .2)
        ..moveTo(_long * .34, 0)
        ..quadraticBezierTo(_long * .42, _w * .06, _long * .5, _w * .2),
      _pen(SnakesColors.tongue, 2.8, cap: StrokeCap.round),
    )
    ..restore();
}

Rect _oval(double x, double y, double rx, double ry) =>
    Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2);

/// A round glow measured in shares of [box], as SVG does it.
Shader glowIn(
  Rect box,
  Offset center,
  double radius,
  List<Color> colors,
  List<double> stops,
) => ui.Gradient.radial(
  center,
  radius,
  colors,
  stops,
  TileMode.clamp,
  (Matrix4.translationValues(
    box.left,
    box.top,
    0,
  )..scaleByDouble(box.width, box.height, 1, 1)).storage,
);

const _scaleSize = Size(11, 8);
const _scaleSharp = 4.0;
ui.Image? _scale;

/// Fine scales over everything.
Paint _scales(double strength) => Paint()
  ..color = _dark.withValues(alpha: strength)
  ..shader = ImageShader(
    _scale ??= _drawScale(),
    TileMode.repeated,
    TileMode.repeated,
    Matrix4.diagonal3Values(1 / _scaleSharp, 1 / _scaleSharp, 1).storage,
    filterQuality: FilterQuality.medium,
  );

ui.Image _drawScale() {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(_scaleSharp);
  final arcs = Path();
  for (final (x, y) in const [(0.0, 8.0), (-5.5, 4.0), (5.5, 4.0)]) {
    arcs
      ..moveTo(x, y)
      ..arcToPoint(Offset(x + 11, y), radius: const Radius.circular(5.5));
  }
  final lights = Path();
  for (final (x, y) in const [(2.2, 7.0), (7.7, 3.0)]) {
    lights
      ..moveTo(x, y)
      ..arcToPoint(
        Offset(x + 3.3, y - 2.6),
        radius: const Radius.circular(3.6),
      );
  }
  canvas
    ..drawPath(arcs, _pen(SnakesColors.scaleDark, 1))
    ..drawPath(lights, _pen(SnakesColors.scaleLight, .9));
  final picture = recorder.endRecording();
  final image = picture.toImageSync(
    (_scaleSize.width * _scaleSharp).toInt(),
    (_scaleSize.height * _scaleSharp).toInt(),
  );
  picture.dispose();
  return image;
}
