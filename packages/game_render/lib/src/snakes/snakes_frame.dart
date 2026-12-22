import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The boards that are plain wood; the others colour the frame and the table
/// their own way.
bool isWooden(Board board) => board == Board.classic || board == Board.wood;

/// A CSS gradient line at [degrees] through [box]: where it starts and which
/// way it goes, one pixel long.
(Offset, Offset) _line(Rect box, double degrees) {
  final turn = degrees * math.pi / 180;
  final way = Offset(math.sin(turn), -math.cos(turn));
  final length = box.width * way.dx.abs() + box.height * way.dy.abs();
  return (box.center - way * (length / 2), way);
}

/// Hard bands that repeat across [box]: each colour with where it ends, in
/// pixels.
Shader _bands(Rect box, double degrees, List<(Color, double)> bands) {
  final (from, way) = _line(box, degrees);
  final whole = bands.last.$2;
  return ui.Gradient.linear(
    from,
    from + way * whole,
    [
      for (final (color, _) in bands) ...[color, color],
    ],
    [
      for (final (at, (_, end)) in bands.indexed) ...[
        at == 0 ? 0 : bands[at - 1].$2 / whole,
        end / whole,
      ],
    ],
    TileMode.repeated,
  );
}

/// The frame round the tiles. It is lit when it is your turn.
class SnakesFrame extends StatelessWidget {
  const SnakesFrame({required this.isMyTurn, required this.child, super.key});

  final bool isMyTurn;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final least = MediaQuery.sizeOf(context).shortestSide / 100;
    final radius = (least * 2).clamp(10.0, 16.0);
    final isArcade = c.board == Board.arcade;
    return CustomPaint(
      painter: OutsideShadows(
        radius: radius,
        shadows: [
          cssShadow(0, 22, 40, SnakesColors.frameDrop),
          if (isArcade && !isMyTurn) ...[
            cssShadow(0, 0, 22, SnakesColors.arcadeGlow),
            cssShadow(0, 0, 0, SnakesColors.arcadeEdge, spread: 2),
          ],
          if (isMyTurn)
            cssShadow(0, 0, 0, c.accent.withValues(alpha: .6), spread: 3)
          else if (!isArcade) ...[
            cssShadow(0, 6, 12, SnakesColors.frameNear),
            cssShadow(0, 2, 0, SnakesColors.frameFoot),
          ],
        ],
      ),
      child: CustomPaint(
        painter: _FramePainter(
          rim: isWooden(c.board) ? null : c.rim,
          radius: radius,
        ),
        child: Padding(
          padding: EdgeInsets.all((least * 2.4).clamp(8, 16)),
          child: child,
        ),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter({required this.rim, required this.radius});

  /// Null for wood.
  final Color? rim;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(box, Radius.circular(radius));
    final fill = Paint();
    if (rim case final rim?) {
      fill.color = rim;
    } else {
      const ends = [4.0, 7.0, 12.0, 14.0, 21.0];
      fill.shader = _bands(box, 93, [
        for (final (at, color) in SnakesColors.frame.indexed) (color, ends[at]),
      ]);
    }
    final (from, _) = _line(box, 140);
    final to = box.center * 2 - from;
    canvas
      ..drawRRect(shape, fill)
      ..drawRRect(
        shape,
        Paint()
          ..shader = ui.Gradient.linear(
            from,
            to,
            SnakesColors.frameShine,
            const [0, .35, .6, 1],
          ),
      )
      ..save()
      ..clipRRect(shape);
    // Only the very edge: a line of light above and of shade below.
    for (final (shift, color) in const [
      (Offset(0, 2), SnakesColors.frameTop),
      (Offset(0, -3), SnakesColors.frameBottom),
    ]) {
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRRect(shape),
          Path()..addRRect(shape.shift(shift)),
        ),
        Paint()..color = color,
      );
    }
    canvas.restore();
    // The groove the tiles lie in.
    final inner = box.deflate((size.width * .024).clamp(8, 16));
    for (final (out, color) in const [
      (4.0, SnakesColors.grooveLight),
      (2.0, SnakesColors.groove),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(inner.inflate(out), Radius.circular(4 + out)),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.rim != rim || old.radius != radius;
}

/// What the board lies on: a wooden table, or the felt of the other boards.
class SnakesTable extends StatelessWidget {
  const SnakesTable({super.key});

  static Color colorOn(GameColors colors) =>
      isWooden(colors.board) ? SnakesColors.tableDark : colors.felt;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: isWooden(c.board)
            ? const _WoodPainter()
            : _ClothPainter(c.felt, c.felt2),
      ),
    );
  }
}

class _WoodPainter extends CustomPainter {
  const _WoodPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas
      ..drawRect(
        box,
        Paint()
          ..shader = ui.Gradient.linear(
            box.topCenter,
            box.bottomCenter,
            SnakesColors.table,
            const [0, .6, 1],
          ),
      )
      ..drawRect(
        box,
        Paint()
          ..shader = _bands(box, 88, const [
            (SnakesColors.none, 7),
            (SnakesColors.boardGap, 9),
            (SnakesColors.boardLight, 15),
            (SnakesColors.boardShade, 16),
            (SnakesColors.none, 27),
          ]),
      );
    // Darker toward the corners.
    canvas
      ..save()
      ..translate(box.center.dx, box.center.dy)
      ..scale(size.width * 1.2, size.height * .9)
      ..drawRect(
        Rect.fromCircle(center: Offset.zero, radius: 1),
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            1,
            const [SnakesColors.none, SnakesColors.tableEdge],
            const [.55, 1],
          ),
      )
      ..restore();
    paintGlow(
      canvas,
      size,
      center: const Offset(.5, .48),
      radius: const Size(.75, .55),
      color: SnakesColors.tableGlow,
      reach: .7,
    );
  }

  @override
  bool shouldRepaint(_WoodPainter old) => false;
}

class _ClothPainter extends CustomPainter {
  const _ClothPainter(this.felt, this.felt2);

  final Color felt;
  final Color felt2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = felt);
    paintGlow(
      canvas,
      size,
      center: const Offset(.5, .48),
      radius: const Size(.75, .55),
      color: felt2,
      reach: .85,
    );
  }

  @override
  bool shouldRepaint(_ClothPainter old) =>
      old.felt != felt || old.felt2 != felt2;
}
