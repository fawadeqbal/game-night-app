import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/tic_tac_toe/tic_tac_toe_painters.dart';

/// A mark on its own, such as on its player's card.
class TicTacToeSign extends StatelessWidget {
  const TicTacToeSign(this.mark, {this.size = 18, super.key});

  final TicTacToeMark mark;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SignPainter(mark));
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.mark);

  final TicTacToeMark mark;

  @override
  void paint(Canvas canvas, Size size) {
    // On a piece of slate, so that it shows on everything.
    final middle = size.center(Offset.zero);
    canvas.drawCircle(
      middle,
      size.width / 2,
      Paint()..color = TicTacToeColors.slateEnd,
    );
    paintTicTacToeMark(canvas, mark, at: middle, reach: size.width * .24);
  }

  @override
  bool shouldRepaint(_SignPainter old) => old.mark != mark;
}

/// A small board with [marks] on it, as a position is written down, for the
/// rules.
class TicTacToePicture extends StatelessWidget {
  const TicTacToePicture(this.marks, {super.key});

  final String marks;

  static const double _size = 54;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(_size),
    painter: _PicturePainter(marks),
  );
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.text);

  final String text;

  @override
  void paint(Canvas canvas, Size size) {
    final position = TicTacToePosition.fromText(text);
    const TicTacToeBoardPainter().paint(canvas, size);
    for (final (cell, mark) in position.marks.indexed) {
      if (mark == null) continue;
      paintTicTacToeMark(canvas, mark, at: ticTacToeCellRect(cell).center);
    }
    if (position.won case final row?) paintTicTacToeRow(canvas, row, 1);
  }

  @override
  bool shouldRepaint(_PicturePainter old) => old.text != text;
}
