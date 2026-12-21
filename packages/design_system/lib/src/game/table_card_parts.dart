import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/table_card.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.tslock`: a dark round lock badge.
class TableLock extends StatelessWidget {
  const TableLock({super.key});

  static const fill = Color(0xB80A080E);
  static const ring = Color(0x59FFFFFF);

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: fill,
      shape: BoxShape.circle,
      boxShadow: [
        cssShadow(0, 6, 14, const Color(0x66000000)),
        cssShadow(0, 0, 0, ring, spread: 2),
      ],
    ),
    child: const CustomPaint(painter: _LockPainter()),
  );
}

class _LockPainter extends CustomPainter {
  const _LockPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // ECO_IC.lock, 18 px in a 38 px badge.
    canvas
      ..translate(10, 10)
      ..scale(18 / 24);
    final p = Paint()
      ..color = GameColors.onFelt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(5, 10.5, 14, 10),
          const Radius.circular(2.2),
        ),
        p,
      )
      ..drawPath(
        Path()
          ..moveTo(8.5, 10.5)
          ..lineTo(8.5, 8)
          ..arcToPoint(
            const Offset(15.5, 8),
            radius: const Radius.circular(3.5),
          )
          ..lineTo(15.5, 10.5),
        p,
      );
  }

  @override
  bool shouldRepaint(_LockPainter old) => false;
}

/// `.tspop`: a gold band across the top right corner.
class TableRibbon extends StatelessWidget {
  const TableRibbon(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Positioned(
    top: 12,
    right: -30,
    child: Transform.rotate(
      angle: 38 * 3.141592653589793 / 180,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 3),
        decoration: BoxDecoration(
          color: GameColors.gold,
          boxShadow: [cssShadow(0, 2, 6, const Color(0x4D000000))],
        ),
        child: Text(
          label.toUpperCase(),
          style: GameType.body(
            10,
            weight: GameFonts.black,
          ).copyWith(letterSpacing: .6, color: GameColors.goldInk),
        ),
      ),
    ),
  );
}

/// The card's three backgrounds, top to bottom in CSS order: a light glow
/// in the middle, a warm one at the top, and the dark gradient.
class TableBackdrop extends CustomPainter {
  const TableBackdrop({required this.light, required this.dark});

  final Color light;
  final Color dark;

  static const warm = Color(0x29FFECBE);

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas
      ..drawRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              mixOklab(dark, TableCard.ink, .52),
              mixOklab(dark, TableCard.deep, .26),
            ],
          ).createShader(box),
      )
      // radial-gradient(70% 30% at 50% 0%, rgba(255,236,190,.16), transparent 80%)
      ..save()
      ..translate(size.width / 2, 0)
      ..scale(size.width * .7, size.height * .3)
      ..drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = const RadialGradient(
            colors: [warm, Color(0x00FFECBE)],
            stops: [0, .8],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
      )
      ..restore()
      // radial-gradient(90% 55% at 50% 50%, color-mix(t1 34%, transparent), transparent 72%)
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width * .9, size.height * .55)
      ..drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = RadialGradient(
            colors: [
              mixOklab(light, TableCard.clear, .34),
              light.withValues(alpha: 0),
            ],
            stops: const [0, .72],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(TableBackdrop old) =>
      old.light != light || old.dark != dark;
}

/// The inset rim, `inset 0 0 0 Wpx colour`.
class TableRim extends CustomPainter {
  const TableRim(this.color, this.width);

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(width / 2),
        Radius.circular(TableCard.radius - width / 2),
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(TableRim old) => old.color != color || old.width != width;
}
