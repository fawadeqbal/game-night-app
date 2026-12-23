import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/ludo/ludo_plan.dart';

/// From the middle of a piece to the end of its picture, and to its edge.
const _pictureHalf = .7;
const _pieceHalf = .45;

final _smooth = Paint()..filterQuality = FilterQuality.medium;

Paint _fill(Color color) => Paint()..color = color;

Paint _pen(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width;

/// Draws a piece of [corner], where a square of the canvas is 1.
void paintLudoPiece(
  Canvas canvas,
  ui.Image pieces,
  int corner,
  Offset middle,
  double scale,
) {
  final width = pieces.width / LudoTrack.corners;
  canvas.drawImageRect(
    pieces,
    Rect.fromLTWH(width * corner, 0, width, pieces.height.toDouble()),
    Rect.fromCircle(center: middle, radius: _pictureHalf * scale),
    _smooth,
  );
}

/// The empty board. It draws its shadow outside of its box.
class LudoBoardPainter extends CustomPainter {
  LudoBoardPainter(this.look) : super(repaint: look.board);

  final LudoLook look;

  @override
  void paint(Canvas canvas, Size size) {
    if (look.board.image case final image?) {
      canvas.drawImageRect(
        image,
        wholeOf(image),
        Rect.fromCircle(
          center: size.center(Offset.zero),
          radius: size.width / 2 * LudoPlan.pictureHalf / LudoPlan.half,
        ),
        _smooth,
      );
    }
  }

  @override
  bool shouldRepaint(LudoBoardPainter old) => old.look != look;
}

/// What a player can do, drawn under the pieces: where they can go from, whom
/// they would send back, and whose turn it is.
@immutable
final class LudoMarks {
  const LudoMarks({
    this.lit,
    this.chosen = const {},
    this.ways = const [],
    this.targets = const {},
  });

  /// The corner that is on turn.
  final int? lit;

  /// Pieces that can go.
  final Set<LudoPieceId> chosen;

  /// Squares on the way to someone who would be sent back, and who.
  final List<LudoSpot> ways;
  final Set<LudoPieceId> targets;
}

/// Everyone's pieces with the marks under them.
class LudoPiecesPainter extends CustomPainter {
  LudoPiecesPainter({
    required this.look,
    required this.corners,
    required this.spotsNow,
    required this.marks,
    required this.beat,
    Listenable? time,
  }) : super(
         repaint: Listenable.merge([
           time,
           beat,
           LudoLook.pieces,
           LudoLook.shadow,
         ]),
       );

  final LudoLook look;

  /// The corner of every seat.
  final Map<int, int> corners;
  final Map<LudoPieceId, LudoSpot> Function() spotsNow;
  final LudoMarks marks;

  /// Round and round, for the rings.
  final Animation<double> beat;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / (2 * LudoPlan.half));
    final glow = (1 - math.cos(beat.value * 2 * math.pi)) / 2;
    if (marks.lit case final corner?) _yard(canvas, corner, glow);
    for (final way in marks.ways) {
      canvas.drawCircle(LudoPlan.of(way), .13, _fill(look.ink));
    }
    // One in the air is drawn over all the others, and one that can go over
    // those it shares a square with.
    int layerOf(MapEntry<LudoPieceId, LudoSpot> piece) => piece.value.z > 0
        ? 2
        : marks.chosen.contains(piece.key)
        ? 1
        : 0;
    final order = spotsNow().entries.toList()
      ..sort((a, b) {
        final byLayer = layerOf(a) - layerOf(b);
        return byLayer != 0 ? byLayer : b.value.y.compareTo(a.value.y);
      });
    for (final MapEntry(key: id, value: spot) in order) {
      final at = LudoPlan.of(spot);
      var scale = LudoPlan.scaleOf(spot);
      if (marks.chosen.contains(id)) {
        scale *= 1 + .07 * glow;
        _dashes(canvas, at, scale);
      } else if (marks.targets.contains(id)) {
        _danger(canvas, at, scale, glow);
      }
      if (LudoLook.shadow.image case final shadow?) {
        _shadow(canvas, shadow, spot);
      }
      if (LudoLook.pieces.image case final pieces?) {
        paintLudoPiece(canvas, pieces, corners[id.seat]!, at, scale);
      }
    }
  }

  /// It stays on the board under a piece that hops, and fades.
  void _shadow(Canvas canvas, ui.Image shadow, LudoSpot spot) {
    // The lamp stands on the left, behind the board.
    final away = const Offset(.4, .45) * spot.z;
    canvas.drawImageRect(
      shadow,
      wholeOf(shadow),
      Rect.fromCircle(
        center: LudoPlan.of(spot.onBoard) + away,
        radius: _pictureHalf * spot.scale,
      ),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = _smooth.color.withValues(alpha: 1 / (1 + spot.z)),
    );
  }

  static const _ring = _pieceHalf + .1;

  /// Turns round a piece that can go.
  void _dashes(Canvas canvas, Offset at, double scale) {
    const count = 7;
    const step = 2 * math.pi / count;
    final box = Rect.fromCircle(center: at, radius: _ring * scale);
    final pen = _pen(look.ink, .1 * scale)..strokeCap = StrokeCap.round;
    canvas.drawCircle(at, (_ring + .07) * scale, _fill(look.ground));
    for (var dash = 0; dash < count; dash++) {
      canvas.drawArc(box, (dash + beat.value) * step, step * .5, false, pen);
    }
  }

  void _danger(Canvas canvas, Offset at, double scale, double glow) => canvas
    ..drawCircle(
      at,
      (_ring + .08 + .12 * glow) * scale,
      _fill(LudoColors.dangerGlow),
    )
    ..drawCircle(at, _ring * scale, _pen(LudoColors.danger, .12 * scale));

  void _yard(Canvas canvas, int corner, double glow) {
    final (x, y) = LudoPlan.yardOf(corner);
    final middle = LudoPlan.of((x: x, y: y, z: 0, scale: 1));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCircle(center: middle, radius: 2.5),
        const Radius.circular(.7),
      ),
      _pen(LudoColors.turn.withValues(alpha: .55 + .45 * glow), .2),
    );
  }

  @override
  bool shouldRepaint(LudoPiecesPainter old) => true;
}
