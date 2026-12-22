import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/base/baked_paint.dart';
import 'package:gn_game_render/src/kat/kat_film.dart';
import 'package:gn_game_render/src/kat/kat_painters.dart';

/// A move that is crossing the board now, and how far it is.
typedef KatShowing = ({KatFilm film, Animation<double> time});

/// Rows that just closed. A new id lights them up again.
typedef KatRows = ({Object id, List<List<int>> rows});

/// The board of Kat with its pieces, and a player's taps on it.
///
/// The board is a picture, and the pieces are only drawn again while one
/// moves.
class KatBoardView extends StatefulWidget {
  const KatBoardView({
    required this.board,
    required this.pieces,
    required this.bottom,
    required this.labelOf,
    this.marks = noMarks,
    this.isMyTurn = false,
    this.showing,
    this.rows,
    this.onTap,
    super.key,
  });

  static const KatMarks noMarks = (
    open: 0,
    movable: 0,
    takeable: 0,
    chosen: null,
  );

  final KatBoard board;

  /// Light and dark, while nothing moves.
  final (int, int) pieces;

  /// Who sits at the bottom of the screen: their pieces come from there.
  final KatSide bottom;
  final KatMarks marks;
  final bool isMyTurn;
  final KatShowing? showing;
  final KatRows? rows;

  /// Null when taps do nothing.
  final ValueChanged<int>? onTap;

  /// Every point as a screen reader says it.
  final String Function(int point) labelOf;

  /// A finger this near to a point, in board units, means that point.
  static const _reach = 80.0;

  @override
  State<KatBoardView> createState() => _KatBoardViewState();
}

class _KatBoardViewState extends State<KatBoardView>
    with SingleTickerProviderStateMixin {
  static const _beat = Duration(milliseconds: 1100);

  /// Shown for as long with reduced motion: it is there to be read.
  late final _rows = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 1500),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void didUpdateWidget(KatBoardView old) {
    super.didUpdateWidget(old);
    if (widget.rows != null && widget.rows?.id != old.rows?.id) {
      unawaited(_rows.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  void _onTapUp(TapUpDetails details, double size) {
    final at = details.localPosition * (katUnits / size);
    final board = widget.board;
    int? nearest;
    var least = KatBoardView._reach;
    for (var point = 0; point < board.size; point++) {
      final away = (katPoint(board, point) - at).distance;
      if (away <= least) (nearest, least) = (point, away);
    }
    if (nearest != null) widget.onTap?.call(nearest);
  }

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final KatBoardView(:board, :marks, :onTap) = widget;
    final radius = (MediaQuery.sizeOf(context).shortestSide * .03).clamp(
      14.0,
      24.0,
    );
    Widget marked({required bool overPieces}) => RepaintBoundary(
      child: Looping(
        period: _beat,
        builder: (context, turn) => CustomPaint(
          size: Size.infinite,
          painter: KatMarksPainter(
            board: board,
            marks: marks,
            overPieces: overPieces,
            turn: turn,
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) => GestureDetector(
        excludeFromSemantics: true,
        onTapUp: onTap == null
            ? null
            : (details) => _onTapUp(details, box.maxWidth),
        child: CustomPaint(
          painter: OutsideShadows(
            radius: radius,
            shadows: [
              cssShadow(0, 26, 44, KatColors.boardDrop),
              cssShadow(0, 8, 14, KatColors.boardNear),
              if (widget.isMyTurn)
                cssShadow(0, 0, 0, c.accent.withValues(alpha: .7), spread: 3)
              else
                cssShadow(0, 2, 0, KatColors.boardFoot),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              BakedPaint(KatBoardPainter(board)),
              RepaintBoundary(
                child: CustomPaint(
                  painter: KatRowsPainter(
                    board: board,
                    rows: widget.rows?.rows ?? const [],
                    time: _rows,
                    isReduced: Motion.of(context).isReduced,
                  ),
                ),
              ),
              if (marks.open != 0) marked(overPieces: false),
              RepaintBoundary(
                child: CustomPaint(
                  painter: _PiecesPainter(
                    board: board,
                    pieces: widget.pieces,
                    showing: widget.showing,
                    bottom: widget.bottom,
                  ),
                ),
              ),
              if (marks.movable != 0 ||
                  marks.takeable != 0 ||
                  marks.chosen != null)
                marked(overPieces: true),
              for (var point = 0; point < board.size; point++)
                _point(point, box.maxWidth / katUnits),
            ],
          ),
        ),
      ),
    );
  }

  Widget _point(int point, double scale) {
    final onTap = widget.onTap;
    return Positioned.fromRect(
      rect: Rect.fromCircle(
        center: katPoint(widget.board, point) * scale,
        radius: KatBoardView._reach * scale,
      ),
      child: Semantics(
        button: onTap != null,
        label: widget.labelOf(point),
        onTap: onTap == null ? null : () => onTap(point),
      ),
    );
  }
}

class _PiecesPainter extends CustomPainter {
  _PiecesPainter({
    required this.board,
    required this.pieces,
    required this.showing,
    required this.bottom,
  }) : super(repaint: showing?.time);

  final KatBoard board;
  final (int, int) pieces;
  final KatShowing? showing;
  final KatSide bottom;

  /// Where pieces come from and go to, off the board.
  static const _away = 130.0;

  Offset _playerOf(KatSide side) =>
      Offset(katUnits / 2, side == bottom ? katUnits + _away : -_away);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / katUnits);
    final frame = switch (showing) {
      null => (light: pieces.$1, dark: pieces.$2, flight: null),
      (:final film, :final time) => film.at(film.total * time.value),
    };
    final radius = katPieceRadius(board);
    for (final (side, points) in [
      (KatSide.light, frame.light),
      (KatSide.dark, frame.dark),
    ]) {
      for (final point in pointsIn(points)) {
        paintKatPiece(canvas, side, at: katPoint(board, point), radius: radius);
      }
    }
    if (frame.flight case (
      :final side,
      :final from,
      :final to,
      :final part,
      :final lift,
    )) {
      final start = from == null ? _playerOf(side) : katPoint(board, from);
      final end = to == null ? _playerOf(side.other) : katPoint(board, to);
      paintKatPiece(
        canvas,
        side,
        at: Offset.lerp(start, end, part)!,
        radius: radius,
        lift: lift,
        // It is gone before it reaches the edge of what is under the board.
        alpha: to == null ? 1 - part * part : 1,
      );
    }
  }

  @override
  bool shouldRepaint(_PiecesPainter old) =>
      old.pieces != pieces ||
      old.showing != showing ||
      old.board != board ||
      old.bottom != bottom;
}
