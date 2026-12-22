import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/snakes/board_geometry.dart';
import 'package:gn_game_render/src/snakes/ladder_painter.dart';
import 'package:gn_game_render/src/snakes/snake_painter.dart';

/// The ladders and snakes on the tiles, and the lamp over all of it.
class ArtPainter extends CustomPainter {
  const ArtPainter(this.level);

  final SnakesLevel level;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / boardUnits);
    for (final MapEntry(key: foot, value: top) in SnakesBoard.ladders.entries) {
      paintLadder(canvas, foot, top);
    }
    for (final snake in snakesOf(level)) {
      paintSnake(canvas, snake);
    }
    const board = Rect.fromLTWH(0, 0, boardUnits, boardUnits);
    canvas.drawRect(
      board,
      Paint()
        ..shader = glowIn(
          board,
          const Offset(.28, .2),
          .95,
          SnakesColors.lamp,
          const [0, .55, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(ArtPainter old) => old.level != level;
}

/// What moves under the snakes: the squares a pawn is walking over and now
/// and then a tongue.
class TrailPainter extends CustomPainter {
  TrailPainter({
    required this.squares,
    required this.snakes,
    required this.flick,
  }) : super(repaint: flick);

  final List<int> squares;
  final List<SnakeShape> snakes;

  /// Which snake shows its tongue, and how far.
  final ValueNotifier<(int, double)> flick;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / boardUnits);
    final edge = Paint()
      ..color = SnakesColors.trailEdge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final (at, square) in squares.indexed) {
      final isLast = at == squares.length - 1;
      final (radius, color) = isLast
          ? (40.0, SnakesColors.trailEnd)
          : (30.0, SnakesColors.trail);
      canvas
        ..drawCircle(centreOf(square), radius, Paint()..color = color)
        ..drawCircle(centreOf(square), radius, edge);
    }
    final (which, out) = flick.value;
    if (which < snakes.length) paintTongue(canvas, snakes[which], out);
  }

  @override
  bool shouldRepaint(TrailPainter old) =>
      old.squares != squares || old.snakes != snakes;
}
