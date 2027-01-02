import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/archery_colors.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/art_canvas.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

void _paintFace(Canvas canvas, Offset middle, double radius) {
  for (final (at, color) in ArcheryColors.face.indexed) {
    canvas.drawCircle(
      middle,
      radius * (1 - at / ArcheryColors.face.length),
      Paint()..color = color,
    );
  }
}

/// A target with an arrow in its middle, for where the game is named. [ground]
/// is the shadow under it.
void paintArcheryArt(Canvas canvas, {required Color ground}) {
  canvas
    ..oval(75, 102, 48, 6, ground)
    ..stroke('M52 78L44 101M98 78L106 101', ArcheryColors.stand, 6)
    ..disc(75, 50, 45, ArcheryColors.stand);
  _paintFace(canvas, const Offset(75, 50), 41);
  canvas
    ..stroke('M75 50L117 22', ArcheryColors.shaft, 3.4, cap: StrokeCap.round)
    ..area('M105 24L119 10L125 17L111 33Z', ArcheryColors.vanes[0]);
}

/// The face of a target, as it is printed.
class TargetFace extends StatelessWidget {
  const TargetFace({this.size = 34, super.key});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _FacePainter());
}

class _FacePainter extends CustomPainter {
  const _FacePainter();

  @override
  void paint(Canvas canvas, Size size) =>
      _paintFace(canvas, size.center(Offset.zero), size.shortestSide / 2);

  @override
  bool shouldRepaint(_FacePainter old) => false;
}

/// The end of an arrow with the vanes of the player in [seat], who can find
/// their own in the target by it.
class ArrowVanes extends StatelessWidget {
  const ArrowVanes(this.seat, {this.size = 18, super.key});

  final int seat;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _VanesPainter(seat));
}

class _VanesPainter extends CustomPainter {
  const _VanesPainter(this.seat);

  final int seat;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final long = size.shortestSide / 2;
    for (var i = 0; i < 3; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 3;
      canvas.drawLine(
        middle,
        middle + Offset(math.cos(angle), math.sin(angle)) * (long * .86),
        Paint()
          ..color = i == 0
              ? ArcheryColors.cockVane
              : ArcheryColors.vanes[seat % ArcheryColors.vanes.length]
          ..strokeWidth = long * .32
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(
      middle,
      long * .3,
      Paint()..color = ArcheryColors.nocks[seat % ArcheryColors.nocks.length],
    );
  }

  @override
  bool shouldRepaint(_VanesPainter old) => old.seat != seat;
}

/// The ring of the sight with its point, as at full draw.
class SightRing extends StatelessWidget {
  const SightRing({this.size = 40, super.key});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _SightPainter());
}

class _SightPainter extends CustomPainter {
  const _SightPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final long = size.shortestSide / 2;
    canvas
      ..drawCircle(
        middle,
        long * .84,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = long * .16
          ..color = ArcheryColors.ready,
      )
      ..drawCircle(middle, long * .16, Paint()..color = ArcheryColors.point);
  }

  @override
  bool shouldRepaint(_SightPainter old) => false;
}

/// Where the wind blows: [across] is metres a second to the right. The harder,
/// the longer and the warmer. It is a place in the world, so it never turns
/// round with the language.
class WindArrow extends StatelessWidget {
  const WindArrow({
    required this.across,
    this.size = const Size(40, 16),
    super.key,
  });

  final double across;
  final Size size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: size, painter: _WindPainter(across));
}

class _WindPainter extends CustomPainter {
  const _WindPainter(this.across);

  final double across;

  static const _strong = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final force = (across.abs() / _strong).clamp(0.0, 1.0);
    final y = size.height / 2;
    final paint = Paint()
      ..strokeWidth = size.height * .2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..color = Color.lerp(ArcheryColors.calm, ArcheryColors.strong, force)!;
    if (across == 0) {
      canvas.drawCircle(size.center(Offset.zero), size.height * .2, paint);
      return;
    }
    final long = size.width * (.45 + .5 * force) / 2;
    final way = across.sign;
    final tip = Offset(size.width / 2 + long * way, y);
    final head = size.height * .38;
    canvas
      ..drawLine(Offset(size.width / 2 - long * way, y), tip, paint)
      ..drawPath(
        Path()
          ..moveTo(tip.dx - head * way, y - head)
          ..lineTo(tip.dx, y)
          ..lineTo(tip.dx - head * way, y + head),
        paint,
      );
  }

  @override
  bool shouldRepaint(_WindPainter old) => old.across != across;
}

/// The wind and how far away the target is, over the range.
class WindPill extends StatelessWidget {
  const WindPill({
    required this.across,
    required this.speed,
    required this.distance,
    super.key,
  });

  final double across;
  final String speed;
  final String distance;

  @override
  Widget build(BuildContext context) {
    final text = GameType.body(
      FontSizes.label,
      weight: GameFonts.black,
      height: 1.15,
    ).copyWith(color: GameColors.onFelt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: ArcheryColors.glass,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          WindArrow(across: across),
          Flexible(child: Text(speed, maxLines: 1, style: text)),
          const SizedBox(
            width: 1,
            height: 16,
            child: ColoredBox(color: ArcheryColors.glassLine),
          ),
          const TargetFace(size: 18),
          Flexible(child: Text(distance, maxLines: 1, style: text)),
        ],
      ),
    );
  }
}
