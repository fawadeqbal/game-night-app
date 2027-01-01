import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Everything on the board is drawn on a square of this size.
const ticTacToeUnits = 1000.0;

/// Where the cells begin, and how wide one is.
const _margin = 92.0;
const ticTacToeCell = (ticTacToeUnits - 2 * _margin) / TicTacToePosition.side;

/// The chalk, and how far a mark goes from the middle of its cell.
const _chalk = 30.0;
const _reach = ticTacToeCell * .27;

Rect ticTacToeCellRect(int cell) => Rect.fromLTWH(
  _margin + cell % TicTacToePosition.side * ticTacToeCell,
  _margin + cell ~/ TicTacToePosition.side * ticTacToeCell,
  ticTacToeCell,
  ticTacToeCell,
);

Color ticTacToeColor(TicTacToeMark mark) =>
    mark == TicTacToeMark.x ? TicTacToeColors.x : TicTacToeColors.o;

Paint _pen(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

/// A mark round [at], as far as it is drawn: [part] goes from 0 to 1.
/// [reach] is how far it goes from there.
void paintTicTacToeMark(
  Canvas canvas,
  TicTacToeMark mark, {
  required Offset at,
  double reach = _reach,
  double part = 1,
  double alpha = 1,
}) {
  if (part <= 0) return;
  final path = mark == TicTacToeMark.x
      ? _cross(at, reach, part)
      : (Path()..addArc(
          Rect.fromCircle(center: at, radius: reach),
          -math.pi * .6,
          // A whole turn is no arc.
          math.min(part, .9999) * 2 * math.pi,
        ));
  final color = ticTacToeColor(mark);
  final width = reach * _chalk / _reach;
  Color fade(double share) => color.withValues(alpha: share * alpha);
  canvas
    ..drawPath(path, _pen(fade(.16), width * 1.9))
    ..drawPath(path, _pen(fade(1), width))
    ..drawPath(
      path.shift(Offset(-width * .14, -width * .14)),
      _pen(
        Color.lerp(color, GameColors.onFelt, .6)!.withValues(alpha: .5 * alpha),
        width * .26,
      ),
    );
}

/// One stroke of an X after the other.
Path _cross(Offset at, double reach, double part) {
  final path = Path();
  for (final (stroke, (from, to)) in [
    (Offset(-reach, -reach), Offset(reach, reach)),
    (Offset(reach, -reach), Offset(-reach, reach)),
  ].indexed) {
    final done = (part * 2 - stroke).clamp(0.0, 1.0);
    if (done == 0) continue;
    final start = at + from;
    final end = at + Offset.lerp(from, to, done)!;
    path
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
  }
  return path;
}

/// The line through [row], as far as it is drawn.
void paintTicTacToeRow(Canvas canvas, List<int> row, double part) {
  if (part <= 0) return;
  final first = ticTacToeCellRect(row.first).center;
  final last = ticTacToeCellRect(row.last).center;
  final way = last - first;
  final more = way / way.distance * (ticTacToeCell * .4);
  final from = first - more;
  final to = Offset.lerp(from, last + more, part)!;
  const color = TicTacToeColors.won;
  canvas
    ..drawLine(from, to, _pen(color.withValues(alpha: .28), _chalk * 1.7))
    ..drawLine(from, to, _pen(color, _chalk * .62));
}

/// The slate in its frame, with the lines between the cells.
class TicTacToeBoardPainter extends CustomPainter {
  const TicTacToeBoardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / ticTacToeUnits);
    RRect sheet(double inset, double radius) => RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, ticTacToeUnits, ticTacToeUnits).deflate(inset),
      Radius.circular(radius),
    );
    final frame = sheet(8, 46);
    final slate = sheet(44, 22);
    canvas
      ..drawRRect(frame, Paint()..color = TicTacToeColors.frame)
      ..save()
      ..clipRRect(frame);
    _grain(canvas);
    canvas
      ..restore()
      ..drawRRect(frame, _pen(TicTacToeColors.frameEdge, 4))
      ..drawRRect(sheet(14, 41), _pen(TicTacToeColors.frameLight, 3))
      ..drawRRect(
        slate,
        Paint()
          ..shader = ui.Gradient.linear(
            slate.outerRect.topLeft,
            slate.outerRect.bottomRight,
            const [TicTacToeColors.slate, TicTacToeColors.slateEnd],
          ),
      )
      ..save()
      ..clipRRect(slate);
    _dust(canvas);
    canvas
      ..restore()
      ..drawRRect(slate, _pen(TicTacToeColors.slateEdge, 7));
    _lines(canvas);
  }

  static void _grain(Canvas canvas) {
    final waves = Path();
    for (var y = 0.0; y < ticTacToeUnits; y += 40) {
      for (var x = 0.0; x < ticTacToeUnits; x += 120) {
        waves
          ..moveTo(x, y + 10)
          ..quadraticBezierTo(x + 30, y + 4, x + 60, y + 11)
          ..quadraticBezierTo(x + 90, y + 18, x + 120, y + 9)
          ..moveTo(x, y + 30)
          ..quadraticBezierTo(x + 40, y + 24, x + 80, y + 32);
      }
    }
    canvas.drawPath(waves, _pen(TicTacToeColors.grain, 3));
  }

  /// Where a hand wiped the slate.
  static void _dust(Canvas canvas) {
    for (final (x, y, bend, width) in const [
      (120.0, 250.0, -90.0, 130.0),
      (330.0, 560.0, 110.0, 170.0),
      (90.0, 830.0, -70.0, 110.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 250, y + bend, x + 560, y - bend / 2),
        _pen(TicTacToeColors.dust, width),
      );
    }
  }

  /// Drawn by hand: each leans a little.
  static void _lines(Canvas canvas) {
    const from = _margin + 14;
    const to = ticTacToeUnits - _margin - 14;
    for (final (at, lean) in const [(1, 3.0), (2, -4.0)]) {
      final way = _margin + at * ticTacToeCell;
      for (final (start, end) in [
        (Offset(way - lean, from), Offset(way + lean, to)),
        (Offset(from, way + lean), Offset(to, way - lean)),
      ]) {
        canvas
          ..drawLine(
            start,
            end,
            _pen(TicTacToeColors.line.withValues(alpha: .14), 24),
          )
          ..drawLine(start, end, _pen(TicTacToeColors.line, 13));
      }
    }
  }

  @override
  bool shouldRepaint(TicTacToeBoardPainter old) => false;
}
