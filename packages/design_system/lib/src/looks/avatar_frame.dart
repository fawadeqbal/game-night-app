import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/looks/look_art.dart';
import 'package:gn_design_system/src/widgets/kept_paint.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:material_ui/material_ui.dart';

/// A ring to wear around an avatar (`.av.fr-*`). The names are the ids in the
/// locker, where `none` is the way to take one off.
enum AvatarFrame {
  none([]),
  silver([Color(0xFFC9D1D9)]),
  ice([Color(0xFF9FE3FF)], glow: Color(0xFFBFF0FF)),
  neon([Color(0xFF39FF88)], glow: Color(0xFF39FF88)),
  gold([Color(0xFFFFC94D)]),
  rainbow(
    [
      Color(0xFFFF5E5E),
      Color(0xFFFFC94D),
      Color(0xFF5CE06A),
      Color(0xFF4FC3FF),
      Color(0xFFB36BFF),
      Color(0xFFFF5E5E),
    ],
    glow: Color(0xFFFFC94D),
    isAlive: true,
  ),
  fire(
    [
      Color(0xFFFF6A00),
      Color(0xFFFFB000),
      Color(0xFFFF6A00),
      Color(0xFFFFB000),
      Color(0xFFFF6A00),
    ],
    glow: Color(0xFFFF3D00),
    isAlive: true,
  ),
  loyal([Color(0xFF2EC4B6)]),
  champion([Color(0xFFFFC94D)], outer: Color(0xFFC42A40)),
  onyx([Color(0xFFE7BB5C)], outer: Color(0xFF17151B), isPicture: true),
  mughal([Color(0xFFF3EFE6)], outer: Color(0xFFD8A93A), isPicture: true),
  truck([Color(0xFFFFC415)], outer: Color(0xFFC8142A), isPicture: true);

  const AvatarFrame(
    this._colors, {
    this.glow,
    this.outer,
    this.isAlive = false,
    this.isPicture = false,
  });

  /// The one with [id]. None for one this version doesn't know.
  factory AvatarFrame.of(String? id) => values.asNameMap()[id] ?? none;

  /// More than one go around the ring.
  final List<Color> _colors;
  final Color? glow;

  /// A second ring around the first.
  final Color? outer;

  /// Turns on a big avatar.
  final bool isAlive;

  /// A premium one, which is a picture. Its colours show until it is read.
  final bool isPicture;

  LookArt? get art => isPicture ? LookArt.of(name, 'frame') : null;
}

/// Draws a [frame] around [child], outside of its box as the web does, so
/// putting one on moves nothing.
class FramedAvatar extends StatelessWidget {
  const FramedAvatar({
    required this.frame,
    required this.size,
    required this.child,
    super.key,
  });

  final AvatarFrame frame;
  final double size;
  final Widget child;

  /// From here on a frame moves. In a list that would only distract, and cost
  /// battery.
  static const double _big = 50;
  static const _turn = Duration(seconds: 3);

  @override
  Widget build(BuildContext context) {
    if (frame == AvatarFrame.none) return child;
    final gap = GameColors.of(context).card;
    final isTurning = frame.isAlive && size >= _big;
    final framed = isTurning
        ? Looping(
            isExtra: true,
            period: _turn,
            builder: (context, turn) => CustomPaint(
              painter: _FramePainter(frame, gap: gap, turn: turn),
              child: child,
            ),
          )
        : child;
    // The glow stands still, also where the ring turns.
    return KeptPaint(
      id: (AvatarFrame, frame, isTurning ? null : gap),
      reach: math.max(_reach, size * (_ArtFrame.share - 1) / 2 + 1),
      art: frame.art,
      painter: isTurning
          ? _GlowPainter(frame)
          : _FramePainter(frame, gap: gap, hasGlow: true),
      child: framed,
    );
  }

  /// With room for the glow.
  static const double _reach = 24;
}

/// An avatar where only its ring has room: with a [frame] it is a little
/// smaller, so that what is next to it stays clear and nothing moves.
class RoomForFrame extends StatelessWidget {
  const RoomForFrame({
    required this.frame,
    required this.size,
    required this.builder,
    super.key,
  });

  final AvatarFrame frame;

  /// Of the avatar without a frame.
  final double size;
  final Widget Function(double size) builder;

  static const double _less = 6;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Center(
      child: builder(frame == AvatarFrame.none ? size : size - _less),
    ),
  );
}

abstract final class _ArtFrame {
  /// How much bigger a frame's picture is than the avatar in it.
  static const share = 520 / 344;
}

/// Of the gap and of each ring. A little thinner around the smallest ones.
double _widthOf(double radius) => radius < 16 ? 2 : 3;

class _GlowPainter extends CustomPainter {
  const _GlowPainter(this.frame);

  final AvatarFrame frame;

  @override
  void paint(Canvas canvas, Size size) {
    final glow = frame.glow;
    if (glow == null) return;
    final radius = size.shortestSide / 2;
    final width = _widthOf(radius);
    canvas.drawCircle(
      size.center(Offset.zero),
      radius + width * 2,
      Paint()
        ..color = glow
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, width * 1.8),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.frame != frame;
}

class _FramePainter extends CustomPainter {
  _FramePainter(
    this.frame, {
    required this.gap,
    this.turn,
    this.hasGlow = false,
  }) : super(repaint: turn);

  final AvatarFrame frame;
  final Color gap;

  /// How far around it is, from 0 to 1.
  final Animation<double>? turn;
  final bool hasGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    if (frame.art?.image case final art?) {
      canvas.drawImageRect(
        art,
        wholeOf(art),
        Rect.fromCircle(center: center, radius: radius * _ArtFrame.share),
        Paint()..filterQuality = FilterQuality.medium,
      );
      return;
    }
    final width = _widthOf(radius);
    final ring = Rect.fromCircle(center: center, radius: radius + width * 2);
    if (hasGlow) _GlowPainter(frame).paint(canvas, size);
    if (frame.outer case final outer?) {
      canvas.drawOval(ring.inflate(width), Paint()..color = outer);
    }
    final colors = frame._colors;
    canvas
      ..drawOval(
        ring,
        colors.length == 1
            ? (Paint()..color = colors.first)
            : (Paint()
                ..shader = SweepGradient(
                  colors: colors,
                  transform: GradientRotation((turn?.value ?? 0) * 2 * math.pi),
                ).createShader(ring)),
      )
      ..drawOval(ring.deflate(width), Paint()..color = gap);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.frame != frame || old.gap != gap || old.turn != turn;
}
