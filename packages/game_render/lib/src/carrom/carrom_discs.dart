import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = width
  ..color = color;

/// The light in the top left of a disc of [radius].
Path _glint(double radius, Offset from, Offset to, double bend) => Path()
  ..moveTo(from.dx * radius, from.dy * radius)
  ..arcToPoint(to * radius, radius: Radius.circular(bend * radius));

Paint _shadow(Offset at, double radius) => Paint()
  ..shader = ui.Gradient.radial(
    at,
    radius,
    [CarromColors.discShadow, CarromColors.discShadow.withValues(alpha: 0)],
    const [.55, 1],
  );

/// A gradient over a disc of [radius], from [center] in shares of its box.
ui.Shader _turned(
  double radius,
  Offset center,
  double reach,
  List<Color> colors,
  double middle,
) => ui.Gradient.radial(
  (center * 2 - const Offset(1, 1)) * radius,
  reach * 2 * radius,
  colors,
  [0, middle, 1],
);

/// Everything a piece of one colour is drawn with, made once.
final class _PieceLook {
  _PieceLook(CarromDiscColors colors)
    : body = Paint()
        ..shader = _turned(_r, const Offset(.38, .32), .8, [
          colors.light,
          colors.body,
          colors.edge,
        ], .7),
      edge = _pen(colors.edge, 2),
      groove = _pen(colors.groove, 1.6),
      inner = _pen(colors.groove.withValues(alpha: colors.groove.a * .8), 1.2),
      dot = Paint()
        ..color = colors.groove.withValues(alpha: colors.groove.a * .7),
      shine = _pen(colors.shine.withValues(alpha: colors.shine.a * .75), 3);

  static const _r = CarromBoard.pieceRadius;
  static const _shadowAt = Offset(4, 6);
  static final _under = _shadow(_shadowAt, _r + 1);
  static final _light = _glint(
    _r,
    const Offset(-.72, -.28),
    const Offset(-.12, -.76),
    .78,
  );
  static final _all = {
    CarromColor.white: _PieceLook(CarromColors.white),
    CarromColor.black: _PieceLook(CarromColors.black),
    CarromColor.queen: _PieceLook(CarromColors.queen),
  };

  final Paint body;
  final Paint edge;
  final Paint groove;
  final Paint inner;
  final Paint dot;
  final Paint shine;

  void paint(Canvas canvas) => canvas
    ..drawCircle(_shadowAt, _r + 1, _under)
    ..drawCircle(Offset.zero, _r, body)
    ..drawCircle(Offset.zero, _r - 1.5, edge)
    ..drawCircle(Offset.zero, _r * .66, groove)
    ..drawCircle(Offset.zero, _r * .4, inner)
    ..drawCircle(Offset.zero, _r * .14, dot)
    ..drawPath(_light, shine);
}

abstract final class _StrikerLook {
  static const _r = CarromBoard.strikerRadius;
  static const _shadowAt = Offset(5, 8);
  static final _under = _shadow(_shadowAt, _r + 2);
  static final _body = Paint()
    ..shader = _turned(
      _r,
      const Offset(.38, .32),
      .85,
      CarromColors.striker,
      .6,
    );
  static final _edge = _pen(CarromColors.strikerEdge, 2);
  static final _ring = _pen(CarromColors.strikerRing, 1.2);
  static final _shine = _pen(CarromColors.aim.withValues(alpha: .85), 3.4);
  static final _light = _glint(
    _r,
    const Offset(-.74, -.3),
    const Offset(-.1, -.8),
    .8,
  );
  static final _star = Path()
    ..addPolygon([
      for (final (x, y) in const [
        (0.0, -.38),
        (.11, -.11),
        (.38, 0.0),
        (.11, .11),
        (0.0, .38),
        (-.11, .11),
        (-.38, 0.0),
        (-.11, -.11),
      ])
        Offset(x, y) * _r,
    ], true);

  static void paint(Canvas canvas, Color band) => canvas
    ..drawCircle(_shadowAt, _r + 2, _under)
    ..drawCircle(Offset.zero, _r, _body)
    ..drawCircle(Offset.zero, _r - 2, _edge)
    ..drawCircle(Offset.zero, _r * .72, _pen(band, 6))
    ..drawCircle(Offset.zero, _r * .72, _ring)
    ..drawPath(_star, Paint()..color = band.withValues(alpha: .9))
    ..drawPath(_light, _shine);

  /// Where the disc is in a picture 1 wide, and its radius. The rest is its
  /// shadow.
  static const _pictureAt = Offset(248 / 520, 242 / 520);
  static const double _pictureRadius = 210 / 520;

  static void paintPicture(Canvas canvas, ui.Image picture, Color band) {
    const side = _r / _pictureRadius;
    canvas
      ..drawImageRect(
        picture,
        wholeOf(picture),
        -_pictureAt * side & const Size.square(side),
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..drawCircle(Offset.zero, _r - 2, _pen(band, 5));
  }
}

/// Draws a piece [at] a point, in board units. [part] is how much of it there
/// is: less while it drops into a pocket or comes back.
void paintCarromPiece(
  Canvas canvas,
  CarromColor color, {
  required Offset at,
  double part = 1,
}) => _place(canvas, at, part, _PieceLook._all[color]!.paint);

/// The same for the striker, with the colour of who shoots on it. A premium
/// board brings its own [picture] of one.
void paintCarromStriker(
  Canvas canvas, {
  required Offset at,
  required Color band,
  double part = 1,
  ui.Image? picture,
}) => _place(
  canvas,
  at,
  part,
  (canvas) => picture == null
      ? _StrikerLook.paint(canvas, band)
      : _StrikerLook.paintPicture(canvas, picture, band),
);

void _place(
  Canvas canvas,
  Offset at,
  double part,
  void Function(Canvas canvas) paint,
) {
  if (part <= 0) return;
  canvas
    ..save()
    ..translate(at.dx, at.dy);
  if (part < 1) {
    canvas
      ..scale(.7 + .3 * part)
      ..saveLayer(
        Rect.fromCircle(center: Offset.zero, radius: 60),
        Paint()..color = CarromColors.aim.withValues(alpha: part),
      );
    paint(canvas);
    canvas.restore();
  } else {
    paint(canvas);
  }
  canvas.restore();
}

/// A piece on its own, such as on its player's card.
class CarromDisc extends StatelessWidget {
  const CarromDisc(this.color, {this.size = 18, super.key});

  final CarromColor color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _DiscPainter(color));
}

class _DiscPainter extends CustomPainter {
  const _DiscPainter(this.color);

  final CarromColor color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / (2 * CarromBoard.pieceRadius));
    paintCarromPiece(canvas, color, at: Offset.zero);
  }

  @override
  bool shouldRepaint(_DiscPainter old) => old.color != color;
}

/// The striker on its own.
class CarromStrikerPicture extends StatelessWidget {
  const CarromStrikerPicture({this.team = 0, this.size = 40, super.key});

  final int team;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _StrikerPainter(
      team,
      GameColors.of(context).board.table?.strikerArt,
    ),
  );
}

class _StrikerPainter extends CustomPainter {
  _StrikerPainter(this.team, this.art) : super(repaint: art);

  final int team;
  final LookArt? art;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / (2 * CarromBoard.strikerRadius));
    paintCarromStriker(
      canvas,
      at: Offset.zero,
      band: CarromColors.teams[team],
      picture: art?.image,
    );
  }

  @override
  bool shouldRepaint(_StrikerPainter old) => old.team != team || old.art != art;
}
