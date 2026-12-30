import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/snakes/pawn.dart';

/// A player's pawn on the board.
@immutable
final class SnakesPawn {
  const SnakesPawn({
    required this.seat,
    required this.square,
    required this.color,
    this.tag,
    this.isMine = false,
    this.isOnTurn = false,
  });

  final int seat;
  final int square;
  final Color color;

  /// Over its head, such as "You".
  final String? tag;

  /// It has a ring round its base, so its player never has to look for it.
  final bool isMine;
  final bool isOnTurn;
}

/// A pawn with everything round it. Its foot is at 90% of its height.
class PawnStand extends StatelessWidget {
  const PawnStand(
    this.pawn, {
    required this.lift,
    required this.boardSize,
    required this.isTagBelow,
    this.scale = 1,
    this.hasTag = true,
    super.key,
  });

  final SnakesPawn pawn;

  /// In shares of its height.
  final double lift;

  /// How much smaller it is drawn. Its tag stays as big as it was.
  final double scale;
  final bool hasTag;
  final double boardSize;

  /// On the top row the tag hangs under it, so it stays on the board.
  final bool isTagBelow;

  static const size = PawnPainter.art;
  static const _pulse = Duration(milliseconds: 1400);

  @override
  Widget build(BuildContext context) {
    final body = _Pawn(
      pawn: pawn,
      lift: lift,
      scale: scale,
      hasTag: hasTag,
      boardSize: boardSize,
      isTagBelow: isTagBelow,
      beat: 0,
    );
    if (!pawn.isMine || !pawn.isOnTurn) return body;
    return Looping(
      period: _pulse,
      builder: (context, turn) => AnimatedBuilder(
        animation: turn,
        builder: (context, _) => _Pawn(
          pawn: pawn,
          lift: lift,
          scale: scale,
          hasTag: hasTag,
          boardSize: boardSize,
          isTagBelow: isTagBelow,
          beat: (1 - math.cos(turn.value * 2 * math.pi)) / 2,
        ),
      ),
    );
  }
}

class _Pawn extends StatelessWidget {
  const _Pawn({
    required this.pawn,
    required this.lift,
    required this.scale,
    required this.hasTag,
    required this.boardSize,
    required this.isTagBelow,
    required this.beat,
  });

  final SnakesPawn pawn;
  final double lift;
  final double scale;
  final bool hasTag;
  final double boardSize;
  final bool isTagBelow;

  /// How far its ring has grown, 0 to 1.
  final double beat;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final height = box.maxHeight;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _GroundPainter(
                pawn: pawn.color,
                color: pawn.isMine ? pawn.color : null,
                isLit: pawn.isOnTurn,
                lift: lift,
                beat: beat,
              ),
            ),
          ),
          Positioned.fill(
            child: Transform.translate(
              offset: Offset(0, -lift * height),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: BakedPaint(PawnPainter(pawn.color))),
                  if (pawn.tag case final tag? when hasTag)
                    Positioned(
                      left: -height,
                      right: -height,
                      top: isTagBelow ? height * 1.04 : null,
                      bottom: isTagBelow ? null : height * .97,
                      child: Center(
                        child: Transform.scale(
                          scale: 1 / scale,
                          alignment: isTagBelow
                              ? Alignment.topCenter
                              : Alignment.bottomCenter,
                          child: Transform.translate(
                            offset: Offset(0, -2.5 * beat),
                            child: _Tag(
                              tag,
                              color: pawn.color,
                              size: pawn.isMine
                                  ? (boardSize * .028).clamp(10, 16)
                                  : (boardSize * .026).clamp(9, 15),
                              isBelow: isTagBelow,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// The shadow, the light and the ring under a pawn. They stay on the board
/// when it hops.
class _GroundPainter extends CustomPainter {
  const _GroundPainter({
    required this.pawn,
    required this.color,
    required this.isLit,
    required this.lift,
    required this.beat,
  });

  /// Its light on its player's turn.
  final Color pawn;

  /// Of the ring. Null without one.
  final Color? color;
  final bool isLit;
  final double lift;
  final double beat;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    final foot = Rect.fromLTRB(
      width * .08,
      height * .83,
      width * .92,
      height * .99,
    );
    void glow(Rect box, List<Color> colors, List<double> stops) {
      canvas
        ..save()
        ..translate(box.center.dx, box.center.dy)
        ..scale(box.width / 2, box.height / 2)
        ..drawCircle(
          Offset.zero,
          1,
          Paint()..shader = ui.Gradient.radial(Offset.zero, 1, colors, stops),
        )
        ..restore();
    }

    if (isLit) {
      glow(
        Rect.fromCenter(
          center: foot.center.translate(0, foot.height * .08),
          width: foot.width * 1.5,
          height: foot.height * 1.5,
        ),
        [
          Color.lerp(pawn, SnakesColors.light, .5)!.withValues(alpha: .75),
          pawn.withValues(alpha: .45),
          pawn.withValues(alpha: 0),
        ],
        const [0, .55, 1],
      );
    } else {
      final scale = 1 - math.min(.55, lift / 1.2);
      glow(
        Rect.fromCenter(
          center: foot.center.translate(foot.width * .14, foot.height * .08),
          width: foot.width * scale,
          height: foot.height * scale,
        ),
        [
          SnakesColors.pawnShadow.withValues(
            alpha: SnakesColors.pawnShadow.a * scale,
          ),
          SnakesColors.pawnShadow.withValues(alpha: 0),
        ],
        const [0, 1],
      );
    }
    final color = this.color;
    if (color == null) return;
    final full = Rect.fromLTRB(
      -width * .14,
      height * .76,
      width * 1.14,
      height * 1.06,
    );
    final grown = 1 + .28 * beat;
    final ring = Rect.fromCenter(
      center: full.center,
      width: full.width * grown,
      height: full.height * grown,
    ).deflate(1.25);
    glow(
      ring,
      [color.withValues(alpha: .45), color.withValues(alpha: 0)],
      const [0, 1],
    );
    Paint pen(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    // Its light, as rings over each other: a blur would be worked out anew in
    // every frame.
    final near = 4 + 5 * beat;
    final soft = 3 + 3 * beat;
    for (final reach in const [-.5, .5, 1.5, 2.5]) {
      canvas.drawOval(
        ring,
        pen(color.withValues(alpha: .22), near + soft * reach),
      );
    }
    canvas
      ..drawOval(ring, pen(color, 2.5))
      ..drawOval(
        ring.deflate(1.75),
        pen(SnakesColors.light.withValues(alpha: .55), 1),
      );
  }

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.pawn != pawn ||
      old.color != color ||
      old.isLit != isLit ||
      old.lift != lift ||
      old.beat != beat;
}

/// Whose pawn it is, with a point toward it.
class _Tag extends StatelessWidget {
  const _Tag(
    this.text, {
    required this.color,
    required this.size,
    required this.isBelow,
  });

  final String text;
  final Color color;
  final double size;
  final bool isBelow;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PointPainter(isBelow: isBelow, size: size),
    child: Container(
      padding: EdgeInsets.fromLTRB(
        size * .55,
        size * .2,
        size * .55,
        size * .15,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
        border: Border.all(color: SnakesColors.light, width: 1.5),
        boxShadow: [
          cssShadow(0, 2, 0, SnakesColors.tagShadow),
          cssShadow(0, 4, 10, SnakesColors.tagShadow),
        ],
      ),
      child: Text(
        text,
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: GameType.display(
          size,
          letterSpacing: .04,
        ).copyWith(height: 1.15, color: SnakesColors.tagInk),
      ),
    ),
  );
}

class _PointPainter extends CustomPainter {
  const _PointPainter({required this.isBelow, required this.size});

  final bool isBelow;
  final double size;

  @override
  void paint(Canvas canvas, Size box) {
    final half = size * .31;
    final edge = isBelow ? 0.0 : box.height;
    final tip = isBelow ? -size * .42 : box.height + size * .42;
    canvas.drawPath(
      Path()..addPolygon([
        Offset(box.width / 2 - half, edge),
        Offset(box.width / 2 + half, edge),
        Offset(box.width / 2, tip),
      ], true),
      Paint()..color = SnakesColors.light,
    );
  }

  @override
  bool shouldRepaint(_PointPainter old) =>
      old.isBelow != isBelow || old.size != size;
}
