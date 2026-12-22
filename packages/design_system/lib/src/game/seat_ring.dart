import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/player_seat.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// `.ring`: the avatar in a conic progress ring (3 px padding), with the
/// active halo, the finished tick and any game marker.
class SeatRing extends StatefulWidget {
  const SeatRing({required this.info, required this.size, super.key});

  final SeatInfo info;
  final double size;

  static const track = Color(0x2EFFFFFF);
  static const halo = Color(0xD9FFC94D);
  static const tickEdge = Color(0xFF7D1426);

  @override
  State<SeatRing> createState() => _SeatRingState();
}

class _SeatRingState extends State<SeatRing>
    with SingleTickerProviderStateMixin {
  late final _halo = AnimationController(vsync: this);

  bool get _active => widget.info.state == SeatState.active;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _halo.duration = Motion.of(context).seatHalo;
    _sync();
  }

  @override
  void didUpdateWidget(SeatRing old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (_active && _halo.duration != Duration.zero) {
      if (!_halo.isAnimating) _halo.repeat();
    } else {
      _halo
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _halo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final info = widget.info;
    final s = widget.size;
    final p = info.state == SeatState.done
        ? 1.0
        : info.progress.clamp(0.0, 1.0);
    final ring = Container(
      width: s,
      height: s,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // conic-gradient(colour p%, rgba(255,255,255,.18) 0), from the top.
        gradient: SweepGradient(
          colors: [
            info.ringColor,
            info.ringColor,
            SeatRing.track,
            SeatRing.track,
          ],
          stops: [0, p, p, 1],
          transform: const GradientRotation(-math.pi / 2),
        ),
      ),
      child: GameAvatar(
        name: info.initialOf ?? info.name,
        color: info.color,
        size: s - 6,
        fontSize: s * 18 / 44,
        image: info.image,
        isTalking: info.isTalking,
        ring: AvatarRing(info.gap ?? c.felt2, 2),
      ),
    );
    return SizedBox.square(
      dimension: s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_active)
            // `0 0 12px 3px rgba(255,201,77,.85)`, breathing (50% opacity 1).
            AnimatedBuilder(
              animation: _halo,
              child: ring,
              builder: (context, child) {
                final v = _halo.value;
                final t = Curves.easeInOut.transform(
                  v < .5 ? v * 2 : 2 - v * 2,
                );
                return CustomPaint(
                  foregroundPainter: t == 0
                      ? null
                      : OutsideShadows(
                          radius: s / 2,
                          shadows: [
                            cssShadow(
                              0,
                              0,
                              12,
                              SeatRing.halo.withValues(alpha: .85 * t),
                              spread: 3,
                            ),
                          ],
                        ),
                  child: child,
                );
              },
            )
          else
            ring,
          if (info.marker != null)
            Positioned(left: -2, bottom: -2, child: info.marker!),
          if (info.state == SeatState.done)
            Positioned(right: -2, bottom: -2, child: _Tick(c)),
        ],
      ),
    );
  }
}

/// `.ck`: a 20 px accent tick with a dark edge.
class _Tick extends StatelessWidget {
  const _Tick(this.c);

  final GameColors c;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: c.accent,
      shape: BoxShape.circle,
      boxShadow: [cssShadow(0, 0, 0, SeatRing.tickEdge, spread: 2)],
    ),
    // Drawn, not a ✓ glyph: Nunito has none, and a fallback font would
    // differ per device.
    child: CustomPaint(
      size: const Size.square(20),
      painter: _TickPainter(c.accentInk),
    ),
  );
}

class _TickPainter extends CustomPainter {
  const _TickPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(6, 10.2)
        ..lineTo(8.8, 13)
        ..lineTo(14, 7.4),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.color != color;
}
