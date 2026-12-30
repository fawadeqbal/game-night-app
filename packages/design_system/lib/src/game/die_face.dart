import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/widgets/kept_paint.dart';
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
    this.skin = DiceSkin.classic,
    super.key,
  });

  final int value;
  final double size;

  /// A rolled six: the warm face of `.six .face`.
  final bool lucky;
  final DiceSkin skin;

  @override
  Widget build(BuildContext context) => KeptPaint(
    id: (DieFace, value, lucky, skin),
    size: Size.square(size),
    painter: DieFacePainter(value: value, lucky: lucky, skin: skin),
    art: skin.art,
  );
}

/// Paints a [DieFace]; also used straight on a canvas by the 3D die.
class DieFacePainter extends CustomPainter {
  const DieFacePainter({
    required this.value,
    this.lucky = false,
    this.isSquare = false,
    this.skin = DiceSkin.classic,
    this.tint,
  });

  final int value;
  final bool lucky;

  /// Out to its corners, as a side of a die that is turned.
  final bool isSquare;
  final DiceSkin skin;

  /// The colour of a classic die, when it is not white.
  final Color? tint;

  /// The radius of its corners, for a face of 1.
  static const round = .18;

  static const luckyFill = Color(0xFFFFF4C9);
  static const onePip = Color(0xFFC42A40);
  static const _rim = Color(0x1F000000);
  static const _gloss = Color(0xE6FFFFFF);

  /// Of a die that is no plain white one.
  static const _softGloss = Color(0x59FFFFFF);
  static const _luckyGloss = Color(0x2EFFFFFF);
  static const _luckyArt = Color(0x14FFE9AE);

  /// What the glow of a skin is measured on.
  static const _whole = 92;
  static const _pipShade = Color(0x99000000);

  /// The face with [value] pips from a premium die's [faces], into [box].
  static void drawArt(Canvas canvas, ui.Image faces, int value, Rect box) {
    final side = faces.height.toDouble();
    canvas.drawImageRect(
      faces,
      // A hair inside, so nothing of the next face shows at the edge.
      Rect.fromLTWH((value - 1) * side, 0, side, side).deflate(.5),
      box,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  /// The picture has round corners. Here its outermost colour goes on from each
  /// of them until the face is square. The rim inside it stays round.
  void _fillCorners(Canvas canvas, ui.Image faces, double s) {
    const steps = 16;
    final side = faces.height.toDouble();
    final from = Offset((value - 1) * side, 0);
    final paint = Paint()
      ..shader = ImageShader(
        faces,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.medium,
      );
    for (final (x, y) in const [(-1, -1), (1, -1), (1, 1), (-1, 1)]) {
      final middle = Offset(
        x < 0 ? round : 1 - round,
        y < 0 ? round : 1 - round,
      );
      final ways = [
        for (var at = 0; at <= steps; at++)
          () {
            final angle = at / steps * math.pi / 2;
            return Offset(x * math.cos(angle), y * math.sin(angle));
          }(),
      ];
      // A hair inside, where the picture is solid.
      final colours = [
        for (final way in ways) from + (middle + way * (round - .01)) * side,
      ];
      canvas.drawVertices(
        ui.Vertices(
          VertexMode.triangleStrip,
          [
            for (final way in ways) ...[
              (middle + way * (round - .01)) * s,
              (middle + way * (round / math.max(way.dx.abs(), way.dy.abs()))) *
                  s,
            ],
          ],
          textureCoordinates: [
            for (final colour in colours) ...[colour, colour],
          ],
        ),
        BlendMode.srcOver,
        paint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(isSquare ? 0 : s * round),
    );
    if (skin.art?.image case final faces?) {
      drawArt(canvas, faces, value, Offset.zero & size);
      if (isSquare) _fillCorners(canvas, faces, s);
      if (lucky) canvas.drawRRect(box, Paint()..color = _luckyArt);
      return;
    }
    final tint = skin == DiceSkin.classic ? this.tint : null;
    final isWhite = skin == DiceSkin.classic && tint == null;
    canvas.drawRRect(
      box,
      isWhite && lucky
          ? (Paint()..color = luckyFill)
          : tint != null
          ? (Paint()..color = tint)
          : skin.paintFor(Offset.zero & size),
    );
    if (lucky && !isWhite) {
      canvas.drawRRect(box, Paint()..color = _luckyGloss);
    }
    // inset 0 -6px 12px rgba(0,0,0,.12), inset 0 4px 6px rgba(255,255,255,.9)
    paintInsetShadow(canvas, box, const Offset(0, -6), 12, _rim);
    paintInsetShadow(
      canvas,
      box,
      const Offset(0, 4),
      6,
      isWhite ? _gloss : _softGloss,
    );

    final pad = s * .14;
    final cell = (s - 2 * pad) / 3;
    for (final k in diePips[value]!) {
      final center = Offset(
        pad + cell * (k % 3 + .5),
        pad + cell * (k ~/ 3 + .5),
      );
      final r = cell * (value == 1 ? .95 : .7) / 2;
      final pip = Rect.fromCircle(center: center, radius: r);
      for (final (reach, color) in skin.glow) {
        canvas.drawOval(
          pip,
          Paint()
            ..color = color
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              reach / 2 * s / _whole,
            ),
        );
      }
      canvas.drawOval(
        pip,
        Paint()..color = isWhite && value == 1 ? onePip : skin.pip,
      );
      // It is light itself.
      if (skin.glow.isNotEmpty) continue;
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
      old.value != value ||
      old.lucky != lucky ||
      old.isSquare != isSquare ||
      old.skin != skin ||
      old.tint != tint;
}
