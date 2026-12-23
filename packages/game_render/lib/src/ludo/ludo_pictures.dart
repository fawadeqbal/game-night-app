import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/ludo/ludo_painters.dart';

/// A piece of [corner] on its own, such as on its player's card.
class LudoPiece extends StatelessWidget {
  const LudoPiece(
    this.corner, {
    this.look = LudoLook.classic,
    this.size = 20,
    super.key,
  });

  final int corner;
  final LudoLook look;

  /// How high it is.
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size * .8, size),
    painter: _PiecePainter(look, corner),
  );
}

class _PiecePainter extends CustomPainter {
  _PiecePainter(this.look, this.corner) : super(repaint: look.pieces);

  final LudoLook look;
  final int corner;

  @override
  void paint(Canvas canvas, Size size) {
    if (look.pieces.image case final pieces?) {
      final unit = size.height / 1.5;
      paintLudoPiece(
        canvas,
        pieces,
        corner,
        Offset(size.width / 2, 1.05 * unit),
        unit,
      );
    }
  }

  @override
  bool shouldRepaint(_PiecePainter old) =>
      old.look != look || old.corner != corner;
}

/// The whole board, small, for the rules.
class LudoPicture extends StatelessWidget {
  const LudoPicture({this.width = 54, super.key});

  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * .9),
    painter: LudoBoardPainter(LudoLook.classic),
  );
}
