import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/tic_tac_toe/tic_tac_toe_film.dart';
import 'package:gn_game_render/src/tic_tac_toe/tic_tac_toe_painters.dart';

/// A mark that is being drawn now, and how far it is.
typedef TicTacToeShowing = ({TicTacToeFilm film, Animation<double> time});

/// The board of Tic tac toe with its marks, and a player's taps on it.
class TicTacToeBoardView extends StatelessWidget {
  const TicTacToeBoardView({
    required this.position,
    required this.labelOf,
    this.isMyTurn = false,
    this.showing,
    this.onTap,
    super.key,
  });

  /// While nothing is being drawn.
  final TicTacToePosition position;
  final bool isMyTurn;
  final TicTacToeShowing? showing;

  /// Null when taps do nothing. The empty cells breathe when they do.
  final ValueChanged<int>? onTap;

  /// Every cell as a screen reader says it.
  final String Function(int cell) labelOf;

  static const _beat = Duration(milliseconds: 1600);

  @override
  Widget build(BuildContext context) {
    final edge = TurnTint.edgeOf(context, isMine: isMyTurn);
    final onTap = this.onTap;
    final radius = (MediaQuery.sizeOf(context).shortestSide * .03).clamp(
      14.0,
      24.0,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final scale = box.maxWidth / ticTacToeUnits;
        return CustomPaint(
          painter: OutsideShadows(
            radius: radius,
            shadows: [
              cssShadow(0, 26, 44, TicTacToeColors.boardDrop),
              cssShadow(0, 8, 14, TicTacToeColors.boardNear),
              if (edge.isEmpty) cssShadow(0, 2, 0, TicTacToeColors.boardFoot),
              ...edge,
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              const BakedPaint(TicTacToeBoardPainter()),
              if (onTap != null)
                RepaintBoundary(
                  child: Looping(
                    period: _beat,
                    builder: (context, turn) => CustomPaint(
                      size: Size.infinite,
                      painter: _OpenPainter(position, turn),
                    ),
                  ),
                ),
              RepaintBoundary(
                child: CustomPaint(painter: _MarksPainter(position, showing)),
              ),
              for (var cell = 0; cell < TicTacToePosition.cells; cell++)
                _cell(cell, scale),
            ],
          ),
        );
      },
    );
  }

  Widget _cell(int cell, double scale) {
    final onTap = this.onTap;
    final Rect(:left, :top, :right, :bottom) = ticTacToeCellRect(cell);
    return Positioned.fromRect(
      rect: Rect.fromLTRB(
        left * scale,
        top * scale,
        right * scale,
        bottom * scale,
      ),
      child: Semantics(
        button: onTap != null,
        label: labelOf(cell),
        onTap: onTap == null ? null : () => onTap(cell),
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTap: onTap == null ? null : () => onTap(cell),
        ),
      ),
    );
  }
}

/// A faint dot of the player's own chalk in every cell they can take.
class _OpenPainter extends CustomPainter {
  _OpenPainter(this.position, this.turn) : super(repaint: turn);

  final TicTacToePosition position;
  final Animation<double> turn;

  static const _radius = 17.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / ticTacToeUnits);
    final beat = (1 - math.cos(turn.value * 2 * math.pi)) / 2;
    final paint = Paint()
      ..color = ticTacToeColor(position.next)
          .withValues(alpha: .18 + .26 * beat);
    for (final cell in position.open) {
      canvas.drawCircle(ticTacToeCellRect(cell).center, _radius, paint);
    }
  }

  @override
  bool shouldRepaint(_OpenPainter old) =>
      old.position != position || old.turn != turn;
}

class _MarksPainter extends CustomPainter {
  _MarksPainter(this.position, this.showing) : super(repaint: showing?.time);

  final TicTacToePosition position;
  final TicTacToeShowing? showing;

  /// What is left of a mark that isn't one of the three in a row.
  static const _dimmed = .38;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / ticTacToeUnits);
    final showing = this.showing;
    final position = showing?.film.position ?? this.position;
    final frame = showing == null
        ? const (mark: 1.0, row: 1.0)
        : showing.film.at(showing.film.total * showing.time.value);
    final won = position.won;
    for (final (cell, mark) in position.marks.indexed) {
      if (mark == null) continue;
      paintTicTacToeMark(
        canvas,
        mark,
        at: ticTacToeCellRect(cell).center,
        part: cell == showing?.film.cell ? frame.mark : 1,
        alpha: won == null || won.contains(cell)
            ? 1
            : 1 - (1 - _dimmed) * frame.row,
      );
    }
    if (won != null) paintTicTacToeRow(canvas, won, frame.row);
  }

  @override
  bool shouldRepaint(_MarksPainter old) =>
      old.position != position || old.showing != showing;
}
