import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/kat/kat_painters.dart';

/// A piece on its own, such as on its player's card.
class KatPiece extends StatelessWidget {
  const KatPiece(this.side, {this.size = 18, super.key});

  final KatSide side;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _PiecePainter(side));
}

class _PiecePainter extends CustomPainter {
  const _PiecePainter(this.side);

  final KatSide side;

  @override
  void paint(Canvas canvas, Size size) => paintKatPiece(
    canvas,
    side,
    at: size.center(Offset.zero),
    radius: size.width * .44,
  );

  @override
  bool shouldRepaint(_PiecePainter old) => old.side != side;
}

/// A corner of the board with [light] and [dark] pieces on it, for the rules.
class KatPicture extends StatelessWidget {
  const KatPicture({
    this.light = const [],
    this.dark = const [],
    this.open = const [],
    this.taken = const [],
    this.hasRow = false,
    super.key,
  });

  final List<int> light;
  final List<int> dark;

  /// Points a piece can go to.
  final List<int> open;

  /// The top row is closed.
  final bool hasRow;

  /// Pieces that can be taken.
  final List<int> taken;

  static const double _size = 54;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(_size),
    painter: _PicturePainter(this),
  );
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.picture);

  final KatPicture picture;

  @override
  void paint(Canvas canvas, Size size) {
    final board = KatBoard.of(3);
    final KatPicture(:light, :dark, :open, :taken, :hasRow) = picture;
    canvas.save();
    KatBoardPainter(board).paint(canvas, size);
    canvas
      ..restore()
      ..save();
    if (hasRow) {
      KatRowsPainter(
        board: board,
        rows: const [
          [0, 1, 2],
        ],
        time: const AlwaysStoppedAnimation(0),
        isReduced: true,
      ).paint(canvas, size);
      canvas
        ..restore()
        ..save();
    }
    canvas.scale(size.width / katUnits);
    for (final (side, points) in [
      (KatSide.light, light),
      (KatSide.dark, dark),
    ]) {
      for (final point in points) {
        paintKatPiece(canvas, side, at: katPoint(board, point), radius: 120);
      }
    }
    for (final point in open) {
      canvas.drawCircle(
        katPoint(board, point),
        80,
        Paint()..color = KatColors.open,
      );
    }
    for (final point in taken) {
      canvas.drawCircle(
        katPoint(board, point),
        120,
        Paint()
          ..color = KatColors.taken
          ..style = PaintingStyle.stroke
          ..strokeWidth = 34,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PicturePainter old) => old.picture != picture;
}
