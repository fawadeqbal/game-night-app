import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/base/css_gradients.dart';

/// A table with a cloth on it, lit from above and darker toward the edges.
class ClothTable extends StatelessWidget {
  const ClothTable({
    required this.colors,
    required this.glow,
    required this.edge,
    super.key,
  });

  /// From the top of the screen to the bottom, three of them.
  final List<Color> colors;
  final Color glow;
  final Color edge;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ClothPainter(colors, glow, edge),
    ),
  );
}

class _ClothPainter extends CustomPainter {
  const _ClothPainter(this.colors, this.glow, this.edge);

  final List<Color> colors;
  final Color glow;
  final Color edge;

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
            colors,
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
      color: edge,
      from: .5,
    );
    paintGlow(
      canvas,
      size,
      center: const Offset(.5, .46),
      radius: const Size(.7, .5),
      color: glow,
      reach: .72,
    );
  }

  @override
  bool shouldRepaint(_ClothPainter old) =>
      !listEquals(old.colors, colors) || old.glow != glow || old.edge != edge;
}
