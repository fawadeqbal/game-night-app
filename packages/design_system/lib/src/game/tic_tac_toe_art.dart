import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/tic_tac_toe_colors.dart';
import 'package:gn_design_system/src/game/art_canvas.dart';

/// A small slate with a game on it, for where the game is named. [ground] is
/// the shadow under it.
void paintTicTacToeArt(Canvas canvas, {required Color ground}) {
  const round = StrokeCap.round;
  canvas
    ..oval(75, 102, 60, 6, ground)
    ..placed(at: const Offset(29, 6), () {
      canvas
        ..box(0, 0, 92, 92, TicTacToeColors.frame, radius: 9)
        ..box(6, 6, 80, 80, TicTacToeColors.slate, radius: 4)
        ..stroke(
          'M34 13V79M58 13V79M13 34H79M13 58H79',
          TicTacToeColors.line,
          2.6,
          cap: round,
        );
      for (final (x, y) in [(46.0, 22.0), (46.0, 46.0), (22.0, 70.0)]) {
        canvas.ring(x, y, 7, TicTacToeColors.o, 3.6);
      }
      for (final (x, y) in [(22, 22), (70, 22), (70, 46), (70, 70)]) {
        canvas.stroke(
          'M${x - 6} ${y - 6}L${x + 6} ${y + 6}'
          'M${x + 6} ${y - 6}L${x - 6} ${y + 6}',
          TicTacToeColors.x,
          3.6,
          cap: round,
        );
      }
      canvas.stroke('M70 11V81', TicTacToeColors.won, 2.6, cap: round);
    });
}
