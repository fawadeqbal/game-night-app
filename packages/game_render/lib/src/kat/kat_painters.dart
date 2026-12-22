import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Everything on the board is drawn on a square of this size, as on the web.
const katUnits = 1000.0;

/// The bigger the board, the smaller its pieces.
double katPieceRadius(KatBoard board) => switch (board.pieces) {
  3 => 92,
  6 => 54,
  _ => 44,
};

Offset katPoint(KatBoard board, int point) {
  final (x, y) = board.points[point];
  return Offset(x, y);
}

KatPieceColors _colorsOf(KatSide side) =>
    side == KatSide.light ? KatColors.light : KatColors.dark;

Paint _pen(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

/// A piece's shadow fades out round its edge. This is how much of it is left,
/// by shares of the piece's radius. As a gradient, because a blur would be
/// worked out anew for every piece in every frame.
const _shadowEdge = [
  (.72, 1.0),
  (.86, .84),
  (1.0, .5),
  (1.14, .16),
  (_shadowReach, .0),
];
const _shadowReach = 1.28;
final _shadowStops = [for (final (at, _) in _shadowEdge) at / _shadowReach];

/// A turned piece at [at]. [lift] is how far it is off the board.
void paintKatPiece(
  Canvas canvas,
  KatSide side, {
  required Offset at,
  required double radius,
  double lift = 0,
  double alpha = 1,
}) {
  final colors = _colorsOf(side);
  final r = radius * (1 + lift / 900);
  final body = at.translate(0, -lift);
  final ground = at.translate(0, radius * .16 + lift * .25);
  final soft = KatColors.pieceShadow.a;
  Color fade(Color color) => color.withValues(alpha: color.a * alpha);
  canvas
    ..drawCircle(
      ground,
      radius * _shadowReach,
      Paint()
        ..shader = ui.Gradient.radial(ground, radius * _shadowReach, [
          for (final (_, part) in _shadowEdge)
            fade(KatColors.pieceShadow.withValues(alpha: soft * part)),
        ], _shadowStops),
    )
    ..drawCircle(
      body.translate(0, r * .1),
      r,
      Paint()..color = fade(KatColors.pieceFoot),
    )
    ..drawCircle(body, r, Paint()..color = fade(colors.body))
    ..drawCircle(body, r, _pen(fade(colors.edge), r * .07))
    ..drawCircle(body, r * .62, _pen(fade(colors.ring), r * .07))
    ..drawOval(
      Rect.fromCenter(
        center: body.translate(-r * .28, -r * .34),
        width: r * .72,
        height: r * .44,
      ),
      Paint()..color = fade(colors.shine),
    );
}

/// The wooden board with its lines and points.
class KatBoardPainter extends CustomPainter {
  const KatBoardPainter(this.board);

  final KatBoard board;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / katUnits);
    RRect sheet(double inset, double radius) => RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, katUnits, katUnits).deflate(inset),
      Radius.circular(radius),
    );
    final frame = sheet(8, 46);
    final wood = sheet(22, 36);
    canvas
      ..drawRRect(frame, Paint()..color = KatColors.frame)
      ..save()
      ..clipRRect(frame);
    _grain(canvas);
    canvas
      ..restore()
      ..drawRRect(frame, _pen(KatColors.frameEdge, 4))
      ..drawRRect(wood, Paint()..color = KatColors.wood)
      ..drawRRect(wood, _pen(KatColors.woodEdge, 3));
    final lines = Path();
    for (final (from, to) in board.lines) {
      final Offset(:dx, :dy) = katPoint(board, from);
      final end = katPoint(board, to);
      lines
        ..moveTo(dx, dy)
        ..lineTo(end.dx, end.dy);
    }
    canvas
      ..drawPath(lines.shift(const Offset(0, 3)), _pen(KatColors.lineLight, 11))
      ..drawPath(lines, _pen(KatColors.line, 11));
    final dot = Paint()..color = KatColors.line;
    for (var point = 0; point < board.size; point++) {
      canvas.drawCircle(
        katPoint(board, point),
        katPieceRadius(board) * .3,
        dot,
      );
    }
  }

  /// Three waves in every tile of 120 by 40.
  static void _grain(Canvas canvas) {
    final waves = Path();
    for (var y = 0.0; y < katUnits; y += 40) {
      for (var x = 0.0; x < katUnits; x += 120) {
        waves
          ..moveTo(x, y + 10)
          ..quadraticBezierTo(x + 30, y + 4, x + 60, y + 11)
          ..quadraticBezierTo(x + 90, y + 18, x + 120, y + 9)
          ..moveTo(x, y + 26)
          ..quadraticBezierTo(x + 40, y + 20, x + 80, y + 28)
          ..moveTo(x, y + 36)
          ..quadraticBezierTo(x + 30, y + 33, x + 60, y + 37);
      }
    }
    canvas.drawPath(waves, _pen(KatColors.grain, 3));
  }

  @override
  bool shouldRepaint(KatBoardPainter old) => old.board != board;
}

/// What a player can do now, in sets of points.
typedef KatMarks = ({
  /// Where a piece can go.
  int open,

  /// Pieces that can go somewhere.
  int movable,

  /// Pieces that can be taken.
  int takeable,

  /// The piece that goes next.
  int? chosen,
});

/// The glow on open points and, over the pieces, their rings. [beat] goes
/// from 0 to 1 and back.
class KatMarksPainter extends CustomPainter {
  KatMarksPainter({
    required this.board,
    required this.marks,
    required this.overPieces,
    required this.turn,
  }) : super(repaint: turn);

  final KatBoard board;
  final KatMarks marks;

  /// Rings round pieces. Otherwise the open points, under them.
  final bool overPieces;
  final Animation<double> turn;

  /// With so many open points at once they are smaller and calmer.
  static const _many = 8;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / katUnits);
    final beat = (1 - math.cos(turn.value * 2 * math.pi)) / 2;
    final radius = katPieceRadius(board);
    final KatMarks(:open, :movable, :takeable, :chosen) = marks;
    if (!overPieces) {
      final isMany = countBits(open) > _many;
      final alpha = (isMany ? .4 : .55) * (1 - beat) + .25 * beat;
      for (final point in pointsIn(open)) {
        final at = katPoint(board, point);
        final r = radius * (isMany ? .45 : .6);
        canvas
          ..drawCircle(
            at,
            r,
            Paint()..color = KatColors.open.withValues(alpha: alpha),
          )
          ..drawCircle(
            at,
            r,
            _pen(KatColors.chosen.withValues(alpha: alpha), 4),
          );
      }
      return;
    }
    for (final point in pointsIn(movable)) {
      canvas.drawCircle(
        katPoint(board, point),
        radius,
        _pen(KatColors.open, 6),
      );
    }
    if (chosen != null) {
      final at = katPoint(board, chosen);
      canvas
        ..drawCircle(
          at,
          radius,
          _pen(KatColors.open, 14)
            ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 14),
        )
        ..drawCircle(at, radius, _pen(KatColors.chosen, 10));
    }
    for (final point in pointsIn(takeable)) {
      canvas.drawCircle(
        katPoint(board, point),
        radius,
        _pen(
          Color.lerp(KatColors.taken, KatColors.takenBright, beat)!,
          9 + 6 * beat,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(KatMarksPainter old) =>
      old.marks != marks || old.board != board || old.turn != turn;
}

/// The rows that just closed, for a moment.
class KatRowsPainter extends CustomPainter {
  KatRowsPainter({
    required this.board,
    required this.rows,
    required this.time,
    required this.isReduced,
  }) : super(repaint: time);

  final KatBoard board;
  final List<List<int>> rows;
  final Animation<double> time;
  final bool isReduced;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    if (rows.isEmpty || t >= 1) return;
    canvas.scale(size.width / katUnits);
    final (alpha, width) = isReduced
        ? (.85, 26.0)
        : t < .2
        ? (.95 * t / .2, 10 + 20 * t / .2)
        : (.95 * (1 - t) / .8, 30 - 8 * (t - .2) / .8);
    for (final row in rows) {
      final from = katPoint(board, row.first);
      final to = katPoint(board, row.last);
      final color = KatColors.mill.withValues(alpha: alpha);
      canvas
        ..drawLine(
          from,
          to,
          _pen(color, width + 6)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
        )
        ..drawLine(from, to, _pen(color, width));
    }
  }

  @override
  bool shouldRepaint(KatRowsPainter old) =>
      old.rows != rows || old.board != board || old.isReduced != isReduced;
}
