import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/kept_paint.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of a ranked tier (`tierEmblem` in js/app.js and `.tier`).
enum TierLook {
  bronze(
    shield: Color(0xFFE0A070),
    edge: Color(0xFF9A5A2A),
    chip: [Color(0xFFE0A070), Color(0xFFE0A070)],
    ink: Color(0xFF3A1A05),
  ),
  silver(
    shield: Color(0xFFEEF2F6),
    edge: Color(0xFF8A96A3),
    chip: [Color(0xFFD8DEE5), Color(0xFFD8DEE5)],
    ink: Color(0xFF2A3440),
  ),
  gold(
    shield: Color(0xFFFFE07A),
    edge: Color(0xFFC08A1A),
    chip: [Color(0xFFFFD35C), Color(0xFFFFD35C)],
    ink: Color(0xFF4A3000),
  ),
  diamond(
    shield: Color(0xFFA8F0FF),
    edge: Color(0xFF2A8AB8),
    chip: [Color(0xFFA8F0FF), Color(0xFFD8C8FF)],
    ink: Color(0xFF08304A),
  );

  const TierLook({
    required this.shield,
    required this.edge,
    required this.chip,
    required this.ink,
  });

  final Color shield;
  final Color edge;

  /// From start to end.
  final List<Color> chip;
  final Color ink;
}

/// The shield of a tier, with a star, or a gem for the top one. Its name is
/// always next to it, so it isn't read out.
class TierEmblem extends StatelessWidget {
  const TierEmblem(this.look, {required this.size, this.hasShadow, super.key});

  final TierLook look;
  final double size;

  /// The big ones throw one.
  final bool? hasShadow;

  static const double _big = 60;

  @override
  Widget build(BuildContext context) => KeptPaint(
    id: (TierLook, look, hasShadow ?? size >= _big),
    size: Size.square(size),
    // The shadow is wider than the shield.
    reach: 12,
    painter: _EmblemPainter(look, hasShadow: hasShadow ?? size >= _big),
  );
}

class _EmblemPainter extends CustomPainter {
  const _EmblemPainter(this.look, {required this.hasShadow});

  final TierLook look;
  final bool hasShadow;

  static const double _grid = 64;
  static const _shadow = Color(0x4D000000);
  static const _gem = Color(0xD9FFFFFF);
  static const _gemTop = Color(0xFFE6FBFF);

  static final _shield = Path()
    ..moveTo(32, 4)
    ..lineTo(56, 14)
    ..relativeLineTo(0, 18)
    ..relativeCubicTo(0, 14, -10, 24, -24, 28)
    ..cubicTo(18, 56, 8, 46, 8, 32)
    ..lineTo(8, 14)
    ..close();

  static final _star = Path()
    ..addPolygon(const [
      Offset(32, 18), Offset(36, 27), Offset(46, 28), Offset(38.5, 34.5), //
      Offset(41, 44.5), Offset(32, 39), Offset(23, 44.5), Offset(25.5, 34.5),
      Offset(18, 28), Offset(28, 27),
    ], true);

  static final _gemFace = Path()
    ..addPolygon(const [Offset(22, 26), Offset(42, 26), Offset(32, 42)], true);

  static final _gemCut = Path()
    ..addPolygon(const [
      Offset(22, 26), Offset(27, 20), Offset(37, 20), Offset(42, 26), //
    ], true);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _grid;
    canvas.scale(scale);
    if (hasShadow) {
      canvas.drawPath(
        _shield.shift(Offset(0, 4 / scale)),
        Paint()
          ..color = _shadow
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 / scale),
      );
    }
    canvas
      ..drawPath(_shield, Paint()..color = look.shield)
      ..drawPath(
        _shield,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = look.edge,
      );
    if (look == TierLook.diamond) {
      canvas
        ..drawPath(_gemFace, Paint()..color = _gem)
        ..drawPath(_gemCut, Paint()..color = _gemTop);
    } else {
      canvas.drawPath(_star, Paint()..color = look.edge);
    }
  }

  @override
  bool shouldRepaint(_EmblemPainter old) =>
      old.look != look || old.hasShadow != hasShadow;
}

/// `.tier`: a tier's name in its colours.
class TierChip extends StatelessWidget {
  const TierChip(this.look, this.name, {super.key});

  final TierLook look;
  final String name;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.x10,
      vertical: Space.x2,
    ),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: look.chip),
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Text(
      name,
      maxLines: 1,
      style: GameType.body(
        FontSizes.small,
        weight: GameFonts.black,
      ).copyWith(color: look.ink, letterSpacing: FontSizes.small * .03),
    ),
  );
}
