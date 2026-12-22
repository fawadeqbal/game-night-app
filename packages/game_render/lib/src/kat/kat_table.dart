import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/base/css_gradients.dart';

/// What the board lies on: the board's felt, darker toward the edges.
class KatTable extends StatelessWidget {
  const KatTable({super.key});

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _TablePainter(c.felt, c.felt2),
      ),
    );
  }
}

class _TablePainter extends CustomPainter {
  const _TablePainter(this.felt, this.felt2);

  final Color felt;
  final Color felt2;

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
            [felt, felt2, KatColors.tableEnd],
            const [0, .6, 1],
          ),
      )
      ..drawRect(
        box,
        Paint()
          ..shader = cssBands(box, 45, const [
            (KatColors.thread, 2),
            (KatColors.none, 6),
          ]),
      );
    paintVignette(
      canvas,
      size,
      radius: const Size(1.2, .9),
      color: KatColors.tableEdge,
      from: .5,
    );
    paintGlow(
      canvas,
      size,
      center: const Offset(.5, .46),
      radius: const Size(.7, .5),
      color: KatColors.tableGlow,
      reach: .72,
    );
  }

  @override
  bool shouldRepaint(_TablePainter old) =>
      old.felt != felt || old.felt2 != felt2;
}
