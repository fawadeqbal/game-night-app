import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Where the striker lies and where it is aimed, as it is on the board. The
/// way it goes, ([dx], [dy]), is one long, or nothing while nobody aims.
typedef CarromPose = ({double x, double y, double dx, double dy, double power});

/// What a shot from a [CarromPose] meets first.
@immutable
final class CarromSight {
  const CarromSight._({
    required this.from,
    required this.way,
    required this.end,
    required this.hit,
    required this.isBackHit,
  });

  /// [side] is where the shooter sits.
  factory CarromSight.of(
    CarromPose pose,
    List<CarromPiece> pieces, {
    required int side,
  }) {
    const r = CarromBoard.strikerRadius;
    const reach = r + CarromBoard.pieceRadius;
    final (:x, :y, :dx, :dy, power: _) = pose;
    var least = double.infinity;
    CarromPiece? hit;
    for (final piece in pieces) {
      final (fromX, fromY) = (x - piece.x, y - piece.y);
      final along = fromX * dx + fromY * dy;
      final square =
          along * along - (fromX * fromX + fromY * fromY - reach * reach);
      if (square < 0) continue;
      final away = -along - math.sqrt(square);
      if (away > 0 && away < least) (least, hit) = (away, piece);
    }
    double wall(double at, double step) => step < 0
        ? (r - at) / step
        : step > 0
        ? (CarromBoard.size - r - at) / step
        : double.infinity;
    final cushion = math.min(wall(x, dx), wall(y, dy));
    if (cushion < least) (least, hit) = (math.max(0, cushion), null);
    return CarromSight._(
      from: Offset(x, y),
      way: Offset(dx, dy),
      end: Offset(x + dx * least, y + dy * least),
      hit: hit == null ? null : Offset(hit.x, hit.y),
      isBackHit:
          hit != null &&
          CarromBoard.seenFrom(hit.x, hit.y, side).$2 >= CarromBoard.behind,
    );
  }

  final Offset from;
  final Offset way;

  /// Where the striker is when it touches something.
  final Offset end;

  /// The piece it touches there. Null for a cushion.
  final Offset? hit;

  /// That piece lies on or behind the shooter's own baseline: a foul.
  final bool isBackHit;

  static Paint _pen(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width
    ..color = color;

  /// A line with a soft edge, so it reads on light wood and on dark pieces.
  static void _line(
    Canvas canvas,
    Offset from,
    Offset to,
    Color color,
    double width, {
    double alpha = 1,
  }) {
    for (final (ink, wide) in [
      (CarromColors.aimEdge, width + 4),
      (color, width),
    ]) {
      canvas.drawLine(
        from,
        to,
        _pen(ink.withValues(alpha: ink.a * alpha), wide),
      );
    }
  }

  /// One line to the first thing it meets, a ghost of the striker there, and
  /// where both go from there. A foul is red, with a cross on the piece.
  /// With a [reach] it goes no further than that, and says no more when there
  /// is nothing so near.
  void paint(Canvas canvas, {double? reach}) {
    const r = CarromBoard.strikerRadius;
    final color = isBackHit ? CarromColors.foul : CarromColors.aim;
    if (reach != null && (end - from).distance > r + reach) {
      _line(canvas, from + way * r, from + way * (r + reach), color, 6);
      return;
    }
    if ((end - from).distance > 2 * r) {
      _line(canvas, from + way * r, end - way * r, color, 6);
    }
    canvas
      ..drawCircle(end, r, _pen(CarromColors.aimEdge, 8))
      ..drawCircle(
        end,
        r,
        Paint()
          ..color = isBackHit ? CarromColors.foulGhost : CarromColors.aimGhost,
      )
      ..drawCircle(end, r, _pen(color, 4));
    final hit = this.hit;
    if (hit == null) return;
    if (isBackHit) {
      canvas.drawCircle(
        hit,
        CarromBoard.pieceRadius + 8,
        _pen(CarromColors.foul, 5),
      );
      for (final arm in const [Offset(14, 14), Offset(14, -14)]) {
        _line(canvas, hit - arm, hit + arm, CarromColors.foul, 5);
      }
      return;
    }
    final (:piece, :striker) = CarromPhysics.after(
      way: (way.dx, way.dy),
      toward: (hit.dx - end.dx, hit.dy - end.dy),
    );
    final on = Offset(piece.$1, piece.$2);
    _line(
      canvas,
      hit + on * CarromBoard.pieceRadius,
      hit + on * (CarromBoard.pieceRadius + 140),
      CarromColors.aim,
      5,
    );
    final off = Offset(striker.$1, striker.$2);
    final speed = off.distance;
    if (speed <= .12) return;
    final turn = off / speed;
    _line(
      canvas,
      end + turn * r,
      end + turn * (r + 30 + 80 * speed),
      CarromColors.aim,
      4,
      alpha: .7,
    );
  }
}
