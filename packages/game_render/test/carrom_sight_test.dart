import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

const _r = CarromBoard.strikerRadius;

CarromPose _pose(double x, double degrees) {
  final turn = degrees * math.pi / 180;
  return (
    x: x,
    y: CarromBoard.baseline,
    dx: math.cos(turn),
    dy: math.sin(turn),
    power: 1,
  );
}

CarromSight _sight(CarromPose pose, [List<CarromPiece> pieces = const []]) =>
    CarromSight.of(pose, pieces, side: 0);

CarromRun _run(CarromPose pose) => CarromPhysics.run(
  const [],
  CarromShot.toward(
    from: (pose.x, pose.y),
    dx: pose.dx,
    dy: pose.dy,
    power: .8,
  ),
  hasFrames: true,
);

/// Aims all over the board, from all along the baseline.
Iterable<CarromPose> get _aims sync* {
  for (var x = 200.0; x <= 800; x += 50) {
    for (var degrees = -176.0; degrees < 180; degrees += 3.7) {
      yield _pose(x, degrees);
    }
  }
}

void main() {
  test('the line leaves a cushion as the striker does', () {
    var bounces = 0;
    for (final pose in _aims) {
      final bounce = _sight(pose).bounce;
      if (bounce == null) continue;
      final end = _sight(pose).end;
      final way = bounce.way;
      final free = bounce.free;
      final seen = [
        for (final frame in _run(pose).frames)
          if (!frame[0].isNaN) Offset(frame[0], frame[1]),
      ];
      final from = Offset(pose.x, pose.y);
      final aim = Offset(pose.dx, pose.dy);
      var (at, gone) = (0, 0.0);
      while (at < seen.length &&
          _off(seen[at], from, aim) < .5 &&
          _along(seen[at], from, aim) > gone) {
        gone = _along(seen[at++], from, aim);
      }
      // Between that cushion and the next thing.
      final part = [
        for (final spot
            in seen
                .skip(at)
                .takeWhile((spot) => _along(spot, end, way) < free - 15))
          if (_along(spot, end, way) > 15) spot,
      ];
      if (part.length < 2) continue;
      bounces++;
      final first = part.first;
      final went = part[1] - first;
      // A shot is told in hundredths, so its way is a hair off the aim.
      expect((went / went.distance - way).distance, lessThan(1e-4));
      // The shot moves in steps, so it may leave a little further along.
      expect(_off(first, end, way), lessThan(5), reason: '$pose');
    }
    expect(bounces, greaterThan(1000));
  });

  test('leaves flatter than a mirror would send it', () {
    final (dx, dy) = CarromPhysics.offCushion((.6, -.8), isSide: true);
    expect(dx, closeTo(-.432, 1e-9));
    expect(dy, -.8);
    final (x, y) = CarromPhysics.offCushion((.6, -.8), isSide: false);
    expect(x, .6);
    expect(y, closeTo(.576, 1e-9));
  });

  test('a piece in front of the cushion is met first', () {
    const piece = (id: 1, x: 500.0, y: 300.0);
    final sight = _sight(_pose(500, -90), [piece]);
    expect(sight.hit, const Offset(500, 300));
    expect(sight.bounce, isNull);
    final empty = _sight(_pose(500, -90));
    expect(empty.hit, isNull);
    expect(empty.bounce!.way.dy, closeTo(1, 1e-9));
    expect(empty.end.dy, closeTo(_r, 1e-6));
  });

  test('a pocket has no cushion', () {
    final way = const Offset(40, 40) - const Offset(500, 860);
    final sight = _sight(_pose(500, way.direction * 180 / math.pi));
    expect(sight.bounce, isNull);
    expect(sight.hit, isNull);
    expect(
      (sight.end - const Offset(40, 40)).distance,
      closeTo(CarromBoard.pocketRadius, 1e-6),
    );
  });

  test('no line leaves the bed', () {
    final random = math.Random(5);
    for (var i = 0; i < 2000; i++) {
      final radius = i.isEven ? _r : CarromBoard.pieceRadius;
      final room = CarromBoard.size - 2 * radius;
      final trail = CarromSight.trail(
        Offset(
          radius + random.nextDouble() * room,
          radius + random.nextDouble() * room,
        ),
        Offset.fromDirection(random.nextDouble() * 2 * math.pi),
        radius,
        400,
      );
      for (final at in trail) {
        for (final value in [at.dx, at.dy]) {
          expect(
            value,
            inInclusiveRange(radius - 1e-6, CarromBoard.size - radius + 1e-6),
          );
        }
      }
    }
  });
}

/// How far [at] lies along [way] from [from], and beside it.
double _along(Offset at, Offset from, Offset way) =>
    (at.dx - from.dx) * way.dx + (at.dy - from.dy) * way.dy;
double _off(Offset at, Offset from, Offset way) =>
    ((at.dx - from.dx) * way.dy - (at.dy - from.dy) * way.dx).abs();
