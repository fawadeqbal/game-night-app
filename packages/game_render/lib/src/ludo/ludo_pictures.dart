import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/ludo/ludo_painters.dart';

/// A piece of [corner] on its own, such as on its player's card.
class LudoPiece extends StatelessWidget {
  const LudoPiece(this.corner, {this.size = 20, super.key});

  final int corner;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _PiecePainter(corner));
}

class _PiecePainter extends CustomPainter {
  _PiecePainter(this.corner) : super(repaint: LudoLook.pieces);

  final int corner;

  @override
  void paint(Canvas canvas, Size size) {
    if (LudoLook.pieces.image case final pieces?) {
      canvas.scale(size.width);
      paintLudoPiece(canvas, pieces, corner, const Offset(.5, .5), 1);
    }
  }

  @override
  bool shouldRepaint(_PiecePainter old) => old.corner != corner;
}

/// The whole board, small, for the rules.
class LudoPicture extends StatelessWidget {
  const LudoPicture({this.width = 54, super.key});

  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(width),
    painter: LudoBoardPainter(LudoLook.classic),
  );
}
