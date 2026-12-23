import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/ludo/ludo_plan.dart';

/// The pictures of a piece and of its shadow, in squares, measured from where
/// its foot stands.
const _pieceBox = Rect.fromLTWH(-.6, -1.05, 1.2, 1.5);
const _shadowBox = Rect.fromLTWH(-1.2, -.5, 2.4, 1.6);

final _smooth = Paint()..filterQuality = FilterQuality.medium;

/// Draws a piece of [corner] with its foot on [foot]. [unit] is the size of a
/// square.
void paintLudoPiece(
  Canvas canvas,
  ui.Image pieces,
  int corner,
  Offset foot,
  double unit,
) {
  final width = pieces.width / LudoTrack.corners;
  canvas.drawImageRect(
    pieces,
    Rect.fromLTWH(width * corner, 0, width, pieces.height.toDouble()),
    Rect.fromLTWH(
      foot.dx + _pieceBox.left * unit,
      foot.dy + _pieceBox.top * unit,
      _pieceBox.width * unit,
      _pieceBox.height * unit,
    ),
    _smooth,
  );
}

/// The empty board. It may draw its shadow outside of its box.
class LudoBoardPainter extends CustomPainter {
  LudoBoardPainter(this.look) : super(repaint: look.board);

  final LudoLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final image = look.board.image;
    if (image == null) return;
    final unit = size.width / LudoPlan.board.width;
    canvas.drawImageRect(
      image,
      wholeOf(image),
      -LudoPlan.board.topLeft * unit & LudoPlan.picture * unit,
      _smooth,
    );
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
         repaint: Listenable.merge([time, beat, look.pieces, LudoLook.shadow]),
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
    final unit = size.width / LudoPlan.board.width;
    canvas.translate(-LudoPlan.board.left * unit, -LudoPlan.board.top * unit);
    final spots = spotsNow();
    final glow = (1 - math.cos(beat.value * 2 * math.pi)) / 2;
    if (marks.lit case final corner?) _yard(canvas, corner, unit, glow);
    for (final way in marks.ways) {
      _dot(canvas, way, unit);
    }
    // The nearest is drawn last, and one in the air over all of them.
    final order = spots.entries.toList()
      ..sort((a, b) {
        final byHeight = (a.value.z > 1 ? 1 : 0) - (b.value.z > 1 ? 1 : 0);
        return byHeight != 0 ? byHeight : b.value.y.compareTo(a.value.y);
      });
    if (LudoLook.shadow.image case final shadow?) {
      for (final MapEntry(value: spot) in order) {
        _shadow(canvas, shadow, spot, unit);
      }
    }
    for (final MapEntry(key: id, value: spot) in order) {
      if (marks.chosen.contains(id)) {
        _ring(
          canvas,
          spot,
          unit,
          glow,
          LudoColors.chosen,
          LudoColors.chosenGlow,
        );
      } else if (marks.targets.contains(id)) {
        _ring(
          canvas,
          spot,
          unit,
          glow,
          LudoColors.danger,
          LudoColors.dangerGlow,
        );
      }
    }
    if (look.pieces.image case final pieces?) {
      for (final MapEntry(key: id, value: spot) in order) {
        paintLudoPiece(
          canvas,
          pieces,
          corners[id.seat]!,
          LudoPlan.of(spot) * unit,
          unit * spot.scale,
        );
      }
    }
  }

  /// It stays on the board under a piece that hops, and fades.
  void _shadow(Canvas canvas, ui.Image shadow, LudoSpot spot, double unit) {
    final lift = math.max<double>(0, spot.z - .16);
    final foot = LudoPlan.at(spot.x, spot.y, spot.z - lift) * unit;
    final scale = unit * spot.scale;
    // The lamp stands on the left, behind the board.
    final away = const Offset(.5, .3) * (lift * unit);
    canvas.drawImageRect(
      shadow,
      wholeOf(shadow),
      Rect.fromLTWH(
        foot.dx + away.dx + _shadowBox.left * scale,
        foot.dy + away.dy + _shadowBox.top * scale,
        _shadowBox.width * scale,
        _shadowBox.height * scale,
      ),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = _smooth.color.withValues(alpha: 1 / (1 + lift)),
    );
  }

  void _ring(
    Canvas canvas,
    LudoSpot spot,
    double unit,
    double glow,
    Color color,
    Color halo,
  ) {
    final radius = (.5 + .06 * glow) * unit * spot.scale;
    final box = Rect.fromCenter(
      center: LudoPlan.of(spot) * unit,
      width: radius * 2,
      height: radius * 2 * LudoPlan.flat,
    );
    canvas
      ..drawOval(box.inflate((.12 + .1 * glow) * unit), Paint()..color = halo)
      ..drawOval(
        box,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = .13 * unit,
      );
  }

  void _dot(Canvas canvas, LudoSpot spot, double unit) => canvas.drawOval(
    Rect.fromCenter(
      center: LudoPlan.of(spot) * unit,
      width: .3 * unit,
      height: .3 * unit * LudoPlan.flat,
    ),
    Paint()..color = LudoColors.way,
  );

  void _yard(Canvas canvas, int corner, double unit, double glow) {
    final (x, y) = LudoPlan.yardOf(corner);
    const half = 2.85;
    final box = Rect.fromPoints(
      LudoPlan.at(x - half, y + half, LudoPlan.yardTop) * unit,
      LudoPlan.at(x + half, y - half, LudoPlan.yardTop) * unit,
    );
    final edge = RRect.fromRectAndRadius(box, Radius.circular(.16 * unit));
    Paint pen(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * unit;
    canvas
      ..drawRRect(edge, pen(LudoColors.chosenGlow, .3 + .2 * glow))
      ..drawRRect(edge, pen(LudoColors.chosen, .15));
  }

  @override
  bool shouldRepaint(LudoPiecesPainter old) => true;
}
