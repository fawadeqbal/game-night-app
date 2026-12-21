import 'dart:ui' as ui;

import 'package:gn_design_system/src/board/felt.dart';
import 'package:gn_design_system/src/color/board_palette.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// What every screen sits on (the web's `body` background): the felt
/// colour, faint diagonal stripes and a glow from the top. Galaxy has its
/// star field instead.
class PageBackdrop extends StatelessWidget {
  const PageBackdrop({this.child, super.key});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    if (c.board == Board.galaxy) return Felt(child: child);
    return CustomPaint(
      painter: _BackdropPainter(felt: c.felt, felt2: c.felt2),
      child: child,
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter({required this.felt, required this.felt2});

  final Color felt;
  final Color felt2;

  static const stripe = Color(0x09000000);
  static const clear = Color(0x00000000);

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    // repeating-linear-gradient(45deg, rgba(0,0,0,.035) 0 2px,
    // transparent 2px 5px), from the bottom left corner.
    const along = 5 * 0.7071067811865476;
    final corner = box.bottomLeft;
    canvas
      ..drawRect(box, Paint()..color = felt)
      ..drawRect(
        box,
        Paint()
          ..shader = ui.Gradient.linear(
            corner,
            corner + const Offset(along, -along),
            const [stripe, stripe, clear, clear],
            const [0, .4, .4, 1],
            TileMode.repeated,
          ),
      )
      // radial-gradient(ellipse 80% 50% at 50% 0%, felt2, transparent 70%)
      ..save()
      ..clipRect(box)
      ..translate(size.width / 2, 0)
      ..scale(size.width * .8, size.height * .5)
      ..drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = RadialGradient(
            colors: [felt2, felt2.withValues(alpha: 0)],
            stops: const [0, .7],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BackdropPainter old) =>
      old.felt != felt || old.felt2 != felt2;
}
