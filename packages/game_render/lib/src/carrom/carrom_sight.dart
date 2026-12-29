import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Where the striker lies and where it is aimed, as it is on the board. The
/// way it goes, ([dx], [dy]), is one long, or nothing while nobody aims.
typedef CarromPose = ({double x, double y, double dx, double dy, double power});

/// Where a striker goes from the cushion it met: the [way], one long, and how
/// far it is [free] to go until it meets the next thing.
typedef CarromBounce = ({Offset way, double free});

/// The first thing on somebody's way, and [away] how far it goes until then:
/// a [piece], a cushion, at the side or not, or else a pocket.
typedef _Meeting = ({double away, CarromPiece? piece, bool? isSide});

/// What a shot from a [CarromPose] meets first, and where it goes from a
/// cushion.
@immutable
final class CarromSight {
  const CarromSight._({
    required this.from,
    required this.way,
    required this.end,
    required this.hit,
    required this.isBackHit,
    required this.bounce,
  });

  /// [side] is where the shooter sits.
  factory CarromSight.of(
    CarromPose pose,
    List<CarromPiece> pieces, {
    required int side,
  }) {
    final from = Offset(pose.x, pose.y);
    final way = Offset(pose.dx, pose.dy);
    final first = _meet(from, way, CarromBoard.strikerRadius, pieces);
    final end = from + way * first.away;
    CarromBounce? bounce;
    if (first.isSide case final isSide?) {
      final (dx, dy) = CarromPhysics.offCushion((
        way.dx,
        way.dy,
      ), isSide: isSide);
      final off = Offset(dx, dy);
      final on = off / off.distance;
      final next = _meet(end, on, CarromBoard.strikerRadius, pieces);
      bounce = (way: on, free: next.away);
    }
    final hit = first.piece;
    return CarromSight._(
      from: from,
      way: way,
      end: end,
      hit: _spotOf(hit),
      isBackHit:
          hit != null &&
          CarromBoard.seenFrom(hit.x, hit.y, side).$2 >= CarromBoard.behind,
      bounce: bounce,
    );
  }

  final Offset from;
  final Offset way;

  /// Where the striker is when it touches something.
  final Offset end;

  /// The piece it touches there. Null for a cushion or a pocket.
  final Offset? hit;

  /// That piece lies on or behind the shooter's own baseline: a foul.
  final bool isBackHit;

  /// Null when it doesn't meet a cushion first.
  final CarromBounce? bounce;

  static const _striker = CarromBoard.strikerRadius;
  static const _piece = CarromBoard.pieceRadius;

  /// How far a bounce is drawn: as long as the striker is wide.
  static const _bounceReach = 2 * _striker;

  static Offset? _spotOf(CarromPiece? piece) =>
      piece == null ? null : Offset(piece.x, piece.y);

  /// What a disc of [radius] meets first from [from] along [way], one long.
  static _Meeting _meet(
    Offset from,
    Offset way,
    double radius,
    List<CarromPiece> pieces,
  ) {
    /// How far until it is within [reach] of [spot], or endless.
    double until(double x, double y, double reach) {
      final (fromX, fromY) = (from.dx - x, from.dy - y);
      final along = fromX * way.dx + fromY * way.dy;
      final square =
          along * along - (fromX * fromX + fromY * fromY - reach * reach);
      if (square < 0) return double.infinity;
      final away = -along - math.sqrt(square);
      return away > 0 ? away : double.infinity;
    }

    double wall(double at, double step) => step == 0
        ? double.infinity
        : math.max(
            0,
            (step < 0 ? radius - at : CarromBoard.size - radius - at) / step,
          );
    final across = wall(from.dx, way.dx);
    final down = wall(from.dy, way.dy);
    _Meeting first = (
      away: math.min(across, down),
      piece: null,
      isSide: across < down,
    );
    for (final (x, y) in CarromBoard.pockets) {
      final away = until(x, y, CarromBoard.pocketRadius);
      if (away < first.away) first = (away: away, piece: null, isSide: null);
    }
    for (final piece in pieces) {
      final away = until(piece.x, piece.y, radius + _piece);
      if (away < first.away) first = (away: away, piece: piece, isSide: null);
    }
    return first;
  }

  /// The way of a disc of [radius] for the next [length]: off the cushions as
  /// a shot goes, and into a pocket. It never leaves the bed.
  @visibleForTesting
  static List<Offset> trail(
    Offset from,
    Offset way,
    double radius,
    double length,
  ) {
    final trail = [from];
    var (at, left) = (from, length);
    var on = way;
    while (left > 0 && trail.length < 5) {
      final (:away, piece: _, :isSide) = _meet(at, on, radius, const []);
      at += on * math.min(away, left);
      trail.add(at);
      if (away >= left || isSide == null) break;
      final (dx, dy) = CarromPhysics.offCushion((on.dx, on.dy), isSide: isSide);
      final speed = Offset(dx, dy).distance;
      on = Offset(dx, dy) / speed;
      left = (left - away) * speed;
    }
    return trail;
  }

  static Paint _pen(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  static Color _faded(Color color, double alpha) =>
      color.withValues(alpha: color.a * alpha);

  /// A line with a soft edge, so it reads on light wood and on dark pieces.
  static void _line(
    Canvas canvas,
    Path path,
    Color color,
    double width, {
    double alpha = 1,
  }) {
    for (final (ink, wide) in [
      (CarromColors.aimEdge, width + 4),
      (color, width),
    ]) {
      canvas.drawPath(path, _pen(_faded(ink, alpha), wide));
    }
  }

  static Path _between(Offset from, Offset to) => Path()
    ..moveTo(from.dx, from.dy)
    ..lineTo(to.dx, to.dy);

  /// The [trail] of a disc, from its edge on.
  static void _goesOn(
    Canvas canvas,
    Offset from,
    Offset way,
    double radius,
    double length,
    double width, {
    double alpha = 1,
  }) {
    final path = Path()
      ..addPolygon(trail(from, way, radius, radius + length), false);
    for (final metric in path.computeMetrics()) {
      if (metric.length <= radius) return;
      _line(
        canvas,
        metric.extractPath(radius, metric.length),
        CarromColors.aim,
        width,
        alpha: alpha,
      );
    }
  }

  /// The striker as it will lie at [at].
  static void _ghost(Canvas canvas, Offset at, {bool isFoul = false}) => canvas
    ..drawCircle(at, _striker, _pen(CarromColors.aimEdge, 8))
    ..drawCircle(
      at,
      _striker,
      Paint()..color = isFoul ? CarromColors.foulGhost : CarromColors.aimGhost,
    )
    ..drawCircle(
      at,
      _striker,
      _pen(isFoul ? CarromColors.foul : CarromColors.aim, 4),
    );

  /// One line to the first thing it meets, a ghost of the striker there, and
  /// where both go from there. Off a cushion that is only a little way. A foul
  /// is red, with a cross on the piece.
  /// With a [reach] it goes no further than that, and says no more when there
  /// is nothing so near.
  void paint(Canvas canvas, {double? reach}) {
    final color = isBackHit ? CarromColors.foul : CarromColors.aim;
    final edge = from + way * _striker;
    final away = (end - from).distance;
    if (reach != null && away > _striker + reach) {
      return _line(canvas, _between(edge, edge + way * reach), color, 6);
    }
    if (away > 2 * _striker) {
      _line(canvas, _between(edge, end - way * _striker), color, 6);
    }
    _ghost(canvas, end, isFoul: isBackHit);
    if (bounce case (way: final on, :final free)) {
      final left = reach == null ? _bounceReach : _striker + reach - away;
      final length = math.min(math.min(_bounceReach, left), free);
      if (length > 0) _goesOn(canvas, end, on, _striker, length, 6);
      return;
    }
    final hit = this.hit;
    if (hit == null) return;
    if (isBackHit) {
      canvas.drawCircle(hit, _piece + 8, _pen(CarromColors.foul, 5));
      for (final arm in const [Offset(14, 14), Offset(14, -14)]) {
        _line(canvas, _between(hit - arm, hit + arm), CarromColors.foul, 5);
      }
      return;
    }
    final (:piece, :striker) = CarromPhysics.after(
      way: (way.dx, way.dy),
      toward: (hit.dx - end.dx, hit.dy - end.dy),
    );
    _goesOn(canvas, hit, Offset(piece.$1, piece.$2), _piece, 140, 5);
    final off = Offset(striker.$1, striker.$2);
    final speed = off.distance;
    if (speed <= .12) return;
    _goesOn(canvas, end, off / speed, _striker, 30 + 80 * speed, 4, alpha: .7);
  }
}
