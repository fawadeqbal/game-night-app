import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:material_ui/material_ui.dart';

/// Which of the 3×3 cells hold a pip, for each value (the web's `PIPS`).
const diePips = <int, List<int>>{
  1: [4],
  2: [0, 8],
  3: [0, 4, 8],
  4: [0, 2, 6, 8],
  5: [0, 2, 4, 6, 8],
  6: [0, 2, 3, 5, 6, 8],
};

/// One flat face of the die (`.face`): rounded 18%, 14% padding, pips 70%
/// of a third, the one pip red and bigger.
class DieFace extends StatelessWidget {
  const DieFace({
    required this.value,
    required this.size,
    this.lucky = false,
    super.key,
  });

  final int value;
  final double size;

  /// A rolled six: the warm face of `.six .face`.
  final bool lucky;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: DieFacePainter(value: value, lucky: lucky),
  );
}

/// Paints a [DieFace]; also used straight on a canvas by the 3D die.
class DieFacePainter extends CustomPainter {
  const DieFacePainter({required this.value, this.lucky = false});

  final int value;
  final bool lucky;

  static const luckyFill = Color(0xFFFFF4C9);
  static const onePip = Color(0xFFC42A40);
  static const _rim = Color(0x1F000000);
  static const _gloss = Color(0xE6FFFFFF);
  static const _pipShade = Color(0x99000000);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(s * .18),
    );
    canvas.drawRRect(box, Paint()..color = lucky ? luckyFill : GameColors.die);
    // inset 0 -6px 12px rgba(0,0,0,.12), inset 0 4px 6px rgba(255,255,255,.9)
    paintInsetShadow(canvas, box, const Offset(0, -6), 12, _rim);
    paintInsetShadow(canvas, box, const Offset(0, 4), 6, _gloss);

    final pad = s * .14;
    final cell = (s - 2 * pad) / 3;
    for (final k in diePips[value]!) {
      final center = Offset(
        pad + cell * (k % 3 + .5),
        pad + cell * (k ~/ 3 + .5),
      );
      final r = cell * (value == 1 ? .95 : .7) / 2;
      final pip = Rect.fromCircle(center: center, radius: r);
      canvas.drawOval(
        pip,
        Paint()..color = value == 1 ? onePip : GameColors.pip,
      );
      // inset 0 2px 3px rgba(0,0,0,.6)
      paintInsetShadow(
        canvas,
        RRect.fromRectAndRadius(pip, Radius.circular(r)),
        const Offset(0, 2),
        3,
        _pipShade,
      );
    }
  }

  @override
  bool shouldRepaint(DieFacePainter old) =>
      old.value != value || old.lucky != lucky;
}
