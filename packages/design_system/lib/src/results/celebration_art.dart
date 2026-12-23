import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/results/podium_player.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:material_ui/material_ui.dart';

/// The winner's cup (`.cmcup`) with whoever won it: one player, or both
/// partners of a team. Silver for second place.
class TrophyArt extends StatelessWidget {
  const TrophyArt({
    required this.winners,
    this.isSilver = false,
    this.size = 170,
    super.key,
  });

  /// One or two. They stand at the cup's foot, partners on both sides.
  final List<PlayerFace> winners;
  final bool isSilver;
  final double size;

  /// `.cmav`.
  static Widget _face(PlayerFace winner) => GameAvatar(
    name: winner.name,
    color: winner.color,
    image: winner.image,
    size: 56,
    fontSize: 24,
    ring: AvatarRing.gold.unless(winner.frame),
    frame: winner.frame,
  );

  static const _grey = ColorFilter.matrix([
    ..._luma,
    ..._luma,
    ..._luma,
    ...[0, 0, 0, 1, 0],
  ]);

  /// `grayscale(1) brightness(1.12)`.
  static const _luma = <double>[.238, .801, .081, 0, 0];

  @override
  Widget build(BuildContext context) {
    final cup = CustomPaint(size: Size.square(size), painter: const _Cup());
    return MomentGlow(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            if (isSilver)
              ColorFiltered(colorFilter: _grey, child: cup)
            else
              cup,
            if (winners.lastOrNull case final winner?)
              PositionedDirectional(end: 2, bottom: 0, child: _face(winner)),
            if (winners case [final partner, _])
              PositionedDirectional(start: 2, bottom: 0, child: _face(partner)),
          ],
        ),
      ),
    );
  }
}

/// A new level on a gold medal.
class LevelArt extends StatelessWidget {
  const LevelArt(this.level, {this.size = 170, super.key});

  final String level;
  final double size;

  static const double _digits = .4;

  @override
  Widget build(BuildContext context) => MomentGlow(
    child: CustomPaint(
      painter: const _Medal(),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: SizedBox(
            width: size * .56,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                level,
                textScaler: TextScaler.noScaling,
                style: GameType.display(
                  size * _digits,
                  letterSpacing: 0,
                ).copyWith(color: GameColors.goldInk, height: 1),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The light behind a prize, breathing (`.ptglow`).
class MomentGlow extends StatelessWidget {
  const MomentGlow({required this.child, super.key});

  final Widget child;

  static const _reach = .36;
  static const _light = Color(0x8CFFD666);
  static const _edge = Color(0x00FFC94D);

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: Looping(
          isExtra: true,
          period: Motion.of(context).momentGlow,
          builder: (context, turn) => AnimatedBuilder(
            animation: turn,
            builder: (context, child) {
              final breath = (1 - math.cos(turn.value * 2 * math.pi)) / 2;
              return Opacity(
                opacity: .7 + .3 * breath,
                child: Transform.scale(
                  scale: (1 + _reach) * (.92 + .14 * breath),
                  child: child,
                ),
              );
            },
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [_light, _edge],
                  stops: [0, .68],
                ),
              ),
            ),
          ),
        ),
      ),
      child,
    ],
  );
}

/// Rays turning slowly behind a big moment (`.pwrays`).
class MomentRays extends StatelessWidget {
  const MomentRays({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Looping(
      isExtra: true,
      period: Motion.of(context).momentRays,
      builder: (context, turn) => CustomPaint(painter: _RaysPainter(turn)),
    ),
  );
}

class _RaysPainter extends CustomPainter {
  _RaysPainter(this.turn) : super(repaint: turn);

  final Animation<double> turn;

  static const _rays = 16;
  static const _width = math.pi / 20;

  @override
  void paint(Canvas canvas, Size size) {
    final reach = size.longestSide * .53;
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height * .39)
      ..rotate(turn.value * 2 * math.pi);
    final circle = Rect.fromCircle(center: Offset.zero, radius: reach);
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x24FFD666), Color(0x00FFD666)],
        stops: [.19, 1],
      ).createShader(circle);
    for (var i = 0; i < _rays; i++) {
      canvas.drawArc(circle, i * 2 * math.pi / _rays, _width, true, paint);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => false;
}

Paint _line(double width, [Color color = GameColors.goldEdge]) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Path _star(Offset center, double radius) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final at =
        center +
        Offset.fromDirection(
          -math.pi / 2 + i * math.pi / 5,
          i.isEven ? radius : radius * .46,
        );
    i == 0 ? path.moveTo(at.dx, at.dy) : path.lineTo(at.dx, at.dy);
  }
  return path..close();
}

void _shadow(Canvas canvas, Path shape, double unit) => canvas.drawPath(
  shape.shift(Offset(0, 10 / unit)),
  Paint()
    ..color = const Color(0x73000000)
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, 9 / unit),
);

/// The gold cup alone, as the picture of a tournament.
class CupArt extends StatelessWidget {
  const CupArt(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: const _Cup(hasShadow: false),
  );
}

/// `CUP` in js/app.js, on a 64 unit grid.
class _Cup extends CustomPainter {
  const _Cup({this.hasShadow = true});

  final bool hasShadow;

  static const _stem = Color(0xFFE0A92C);
  static const _foot = Color(0xFF7A4A2A);
  static const _starInk = Color(0xFFFFF6D8);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 64;
    canvas.scale(unit);
    final bowl = Path()
      ..moveTo(18, 8)
      ..lineTo(46, 8)
      ..lineTo(46, 20)
      ..arcToPoint(const Offset(18, 20), radius: const Radius.circular(14))
      ..close();
    final handles = Path()
      ..moveTo(18, 12)
      ..lineTo(9, 12)
      ..lineTo(9, 16)
      ..arcToPoint(
        const Offset(18, 25),
        radius: const Radius.circular(9),
        clockwise: false,
      )
      ..moveTo(46, 12)
      ..lineTo(55, 12)
      ..lineTo(55, 16)
      ..arcToPoint(const Offset(46, 25), radius: const Radius.circular(9));
    const stem = Rect.fromLTWH(28, 33, 8, 9);
    final plate = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 42, 24, 7),
      const Radius.circular(2),
    );
    final foot = RRect.fromRectAndRadius(
      const Rect.fromLTWH(16, 49, 32, 8),
      const Radius.circular(3),
    );
    if (hasShadow) {
      _shadow(
        canvas,
        Path()
          ..addPath(bowl, Offset.zero)
          ..addRect(stem)
          ..addRRect(plate)
          ..addRRect(foot),
        unit,
      );
    }
    canvas
      ..drawPath(bowl, Paint()..color = GameColors.gold)
      ..drawPath(bowl, _line(2.5))
      ..drawPath(handles, _line(3))
      ..drawRect(stem, Paint()..color = _stem)
      ..drawRRect(plate, Paint()..color = _stem)
      ..drawRRect(plate, _line(2))
      ..drawRRect(foot, Paint()..color = _foot)
      ..drawPath(_star(const Offset(32, 20), 8.6), Paint()..color = _starInk);
  }

  @override
  bool shouldRepaint(_Cup old) => old.hasShadow != hasShadow;
}

/// A round medal with a toothed rim, on a 64 unit grid.
class _Medal extends CustomPainter {
  const _Medal();

  static const _teeth = 16;
  static const _rim = Color(0xFFE0A92C);
  static const _face = Color(0xFFFFE08A);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 64;
    canvas.scale(unit);
    const center = Offset(32, 32);
    final rim = Path();
    for (var i = 0; i < _teeth * 2; i++) {
      final at =
          center +
          Offset.fromDirection(i * math.pi / _teeth, i.isEven ? 29 : 25.5);
      i == 0 ? rim.moveTo(at.dx, at.dy) : rim.lineTo(at.dx, at.dy);
    }
    rim.close();
    _shadow(canvas, rim, unit);
    canvas
      ..drawPath(rim, Paint()..color = _rim)
      ..drawPath(rim, _line(2))
      ..drawCircle(center, 21, Paint()..color = GameColors.gold)
      ..drawCircle(center, 21, _line(1.5))
      ..drawCircle(center, 18, _line(1.4, _face))
      ..drawPath(_star(const Offset(32, 17.5), 3.4), Paint()..color = _face)
      ..drawPath(_star(const Offset(32, 46.5), 3.4), Paint()..color = _face);
  }

  @override
  bool shouldRepaint(_Medal old) => false;
}
