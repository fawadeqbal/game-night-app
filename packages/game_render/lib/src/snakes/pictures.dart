import 'package:flutter/widgets.dart';
import 'package:gn_game_render/src/snakes/board_geometry.dart';
import 'package:gn_game_render/src/snakes/ladder_painter.dart';
import 'package:gn_game_render/src/snakes/pawn.dart';
import 'package:gn_game_render/src/snakes/snake_painter.dart';

/// A pawn on its own.
class PawnPicture extends StatelessWidget {
  const PawnPicture(this.color, {super.key});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: PawnPainter.art * .9, painter: PawnPainter(color));
}

/// A ladder as it is on the board.
class LadderPicture extends StatelessWidget {
  const LadderPicture({super.key});

  @override
  Widget build(BuildContext context) => const _Picture(4, 26, paintLadder);
}

/// A snake as it is on the board.
class SnakePicture extends StatelessWidget {
  const SnakePicture({super.key});

  @override
  Widget build(BuildContext context) => _Picture(
    17,
    7,
    (canvas, head, tail) =>
        paintSnake(canvas, SnakeShape(head: head, tail: tail, index: 0)),
  );
}

/// What lies between two squares, cut out of the board.
class _Picture extends StatelessWidget {
  const _Picture(this.from, this.to, this.draw);

  final int from;
  final int to;
  final void Function(Canvas canvas, int from, int to) draw;

  static const _scale = .17;

  @override
  Widget build(BuildContext context) {
    final area = Rect.fromPoints(centreOf(from), centreOf(to)).inflate(50);
    return CustomPaint(
      size: area.size * _scale,
      painter: _PicturePainter((canvas) {
        canvas
          ..scale(_scale)
          ..translate(-area.left, -area.top);
        draw(canvas, from, to);
      }),
    );
  }
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.draw);

  final void Function(Canvas canvas) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas);

  @override
  bool shouldRepaint(_PicturePainter old) => false;
}
