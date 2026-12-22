import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/snakes/board_geometry.dart';

/// The hundred tiles with their numbers.
class TilesPainter extends CustomPainter {
  const TilesPainter({
    required this.palette,
    required this.start,
    required this.isWooden,
    this.grain,
  });

  final SnakesPalette palette;

  /// What square 1 says.
  final String start;

  /// The plain board has its own ink for [start].
  final bool isWooden;

  /// The grain of the wood. Null until it has been read.
  final ui.Image? grain;

  /// Every tile a little lighter or darker than the next, always the same.
  static double _chance(int n) {
    final x = math.sin(n * 127.1 + 311.7) * 43758.5453;
    return x - x.floor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / boardUnits);
    for (var n = 1; n <= SnakesBoard.goal; n++) {
      _paintTile(canvas, n);
    }
    const board = Rect.fromLTWH(0, 0, boardUnits, boardUnits);
    if (grain case final grain? when palette.grain > 0) {
      paintImage(
        canvas: canvas,
        rect: board,
        image: grain,
        fit: BoxFit.fill,
        opacity: palette.grain,
        filterQuality: FilterQuality.medium,
      );
    }
    canvas.drawRect(board, Paint()..color = SnakesColors.dust);
    for (var n = 1; n <= SnakesBoard.goal; n++) {
      final corner = centreOf(n) - const Offset(41, 22.5);
      _write(
        canvas,
        '$n',
        corner + const Offset(1, 1.5),
        palette.numberHighlight,
      );
      _write(canvas, '$n', corner, palette.number);
    }
    _paintCrown(canvas);
    _write(
      canvas,
      start,
      centreOf(1) + const Offset(0, 37),
      isWooden ? SnakesColors.start : palette.number,
      size: 19,
      isCentred: true,
    );
  }

  void _paintTile(Canvas canvas, int n) {
    final box = Rect.fromCircle(center: centreOf(n), radius: tileUnits / 2);
    final row = (n - 1) ~/ 10;
    final column = box.left ~/ tileUnits;
    final color = n == SnakesBoard.goal
        ? SnakesColors.goalTile
        : palette.tiles[(row + column * 2) % palette.tiles.length];
    final wear = (_chance(n + 7) * 7).round() / 100;
    final tone = (_chance(n) > .5 ? SnakesColors.light : SnakesColors.dark)
        .withValues(alpha: wear);
    final edge = box.deflate(1.5);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas
      ..drawRect(box, Paint()..color = Color.alphaBlend(tone, color))
      ..drawPath(
        Path()
          ..addPolygon([edge.bottomLeft, edge.topLeft, edge.topRight], false),
        pen..color = SnakesColors.tileLight,
      )
      ..drawPath(
        Path()..addPolygon([
          edge.topRight,
          edge.bottomRight,
          edge.bottomLeft,
        ], false),
        pen..color = SnakesColors.tileDark,
      );
  }

  /// Writes [text] with its baseline at [at].
  static void _write(
    Canvas canvas,
    String text,
    Offset at,
    Color color, {
    double size = 25,
    bool isCentred = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: GameType.display(
          size,
          letterSpacing: isCentred ? .08 : 0,
        ).copyWith(color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(
        canvas,
        at -
            Offset(
              isCentred ? painter.width / 2 : 0,
              painter.computeDistanceToActualBaseline(TextBaseline.alphabetic),
            ),
      )
      ..dispose();
  }

  static void _paintCrown(Canvas canvas) {
    final at = centreOf(SnakesBoard.goal) + const Offset(0, 10);
    final band = RRect.fromLTRBR(-27, 12, 27, 21, const Radius.circular(3));
    final crown = Path()
      ..addPolygon(const [
        Offset(-26, 12),
        Offset(-30, -14),
        Offset(-13, 0),
        Offset(0, -22),
        Offset(13, 0),
        Offset(30, -14),
        Offset(26, 12),
      ], true);
    final pen = Paint()
      ..color = SnakesColors.crownEdge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..drawPath(crown, Paint()..color = SnakesColors.crown)
      ..drawPath(crown, pen)
      ..drawRRect(band, Paint()..color = SnakesColors.crownBand)
      ..drawRRect(band, pen)
      ..drawCircle(
        const Offset(0, -4),
        4,
        Paint()..color = SnakesColors.crownGem,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(TilesPainter old) =>
      old.palette != palette || old.start != start || old.grain != grain;
}
