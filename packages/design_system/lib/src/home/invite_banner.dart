import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/economy/gift_box.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.refban`: invite a friend, on the board's bright gradient.
class InviteBanner extends StatelessWidget {
  const InviteBanner({
    required this.title,
    required this.action,
    required this.onPressed,
    super.key,
  });

  final String title;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: '$title. $action',
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.hero),
          boxShadow: [cssShadow(0, 8, 20, const Color(0x47000000))],
        ),
        foregroundDecoration: const InsetShine(
          radius: Radii.hero,
          color: Color(0x40FFFFFF),
        ),
        child: HeroGradient(
          radius: Radii.hero,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              Space.x12,
              Space.x8,
              Space.x10,
              Space.x8,
            ),
            child: Row(
              spacing: Space.x12,
              children: [
                const GiftBox(size: 36),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.display(FontSizes.title).copyWith(
                      color: GameColors.onFelt,
                      height: 1.1,
                      letterSpacing: 0,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.x14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: GameColors.onFelt.withValues(
                      alpha: pressed ? .8 : 1,
                    ),
                    borderRadius: BorderRadius.circular(Radii.pill),
                  ),
                  child: Text(
                    action,
                    style: GameType.body(
                      FontSizes.bodyL,
                      weight: GameFonts.black,
                    ).copyWith(color: c.felt2, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `--hero`: the board's bright gradient with light from above.
class HeroGradient extends StatelessWidget {
  const HeroGradient({required this.child, this.radius = 0, super.key});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return CustomPaint(
      painter: _HeroPainter(
        colors: [
          mixOklab(c.felt2, const Color(0xFFFF8A4C), .55),
          c.felt2,
          mixOklab(c.felt, const Color(0xFF2A0B4A), .7),
        ],
        radius: radius,
      ),
      child: child,
    );
  }
}

class _HeroPainter extends CustomPainter {
  const _HeroPainter({required this.colors, required this.radius});

  final List<Color> colors;
  final double radius;

  static const _angle = 140 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(box, Radius.circular(radius));
    // A CSS angle runs corner to corner along its own direction.
    final way = Offset(math.sin(_angle), -math.cos(_angle));
    final half =
        way * ((size.width * way.dx.abs() + size.height * way.dy.abs()) / 2);
    final top = Offset(size.width / 2, 0);
    const light = Color(0x38FFFFFF);
    canvas
      ..drawRRect(
        shape,
        Paint()
          ..shader = ui.Gradient.linear(
            box.center - half,
            box.center + half,
            colors,
            const [0, .5, 1],
          ),
      )
      ..drawRRect(
        shape,
        Paint()
          ..shader = ui.Gradient.radial(
            top,
            (box.bottomRight - top).distance,
            [light, light.withValues(alpha: 0)],
            const [0, .6],
          ),
      );
  }

  @override
  bool shouldRepaint(_HeroPainter old) =>
      old.colors.toString() != colors.toString() || old.radius != radius;
}
