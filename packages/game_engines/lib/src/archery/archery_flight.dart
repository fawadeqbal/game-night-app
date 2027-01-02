import 'dart:math' as math;
import 'dart:typed_data';

import 'package:gn_game_engines/src/archery/archery_range.dart';
import 'package:gn_game_engines/src/archery/archery_sway.dart';

/// What a player does with the bow. Nothing else decides where the arrow goes,
/// so the referee works that out by itself and never takes a phone's word.
final class ArcheryShot {
  const ArcheryShot({
    required this.x,
    required this.y,
    required this.held,
    this.pull = 1000,
    this.hands = calm,
  });

  /// Where the ring is without the sway, from the middle of the face, in
  /// millionths of the distance.
  final int x;
  final int y;

  /// Milliseconds from the start of the draw until the string goes.
  final int held;

  /// How far the string is drawn, in thousandths.
  final int pull;

  /// How its archer's hands move: [calm], or [lively] as before 1.21.
  final int hands;
  static const lively = 1;
  static const calm = 2;

  static const widest = 60000;

  /// Less than this lets the string down again.
  static const leastPull = 350;

  bool get isPossible =>
      x.abs() <= widest &&
      y.abs() <= widest &&
      held >= 0 &&
      held <= ArcherySway.longest &&
      pull >= leastPull &&
      pull <= 1000 &&
      (hands == lively || hands == calm);

  /// How far the hands move the sight with this shot at [target].
  (int, int) swayAt(ArcheryTarget target, int seed) =>
      swayOf(target, seed, hands: hands).at(held);

  static ArcherySway swayOf(
    ArcheryTarget target,
    int seed, {
    int hands = calm,
  }) => hands == lively
      ? ArcherySway(seed)
      : ArcherySway.calm(seed, target.ring * 1000000 * .65 / target.distance);
}

/// The air between the archer and the target, in tenths of metres a second.
/// [across] blows to the right and [along] toward the target.
final class ArcheryWind {
  const ArcheryWind(this.across, [this.along = 0]);

  final int across;
  final int along;
}

/// The way of one arrow, worked out with plain sums and roots only. Those come
/// out the same to the last bit on every phone, in browsers and on the server.
final class ArcheryFlight {
  ArcheryFlight._(this.target, this.path, this.x, this.z);

  factory ArcheryFlight.of(
    ArcheryShot shot, {
    required ArcheryTarget target,
    required ArcheryWind wind,
    required int seed,
  }) {
    final (swayX, swayY) = shot.swayAt(target, seed);
    final far = target.distance;
    final slopeX = (shot.x + swayX) / 1000000;
    final slopeZ =
        (shot.y + swayY + target.lift) / 1000000 +
        (ArcheryTarget.middle - ArcheryTarget.eye) / far;
    final speed = slowest + (fastest - slowest) * (shot.pull / 1000);
    final ahead = speed / math.sqrt(1 + slopeX * slopeX + slopeZ * slopeZ);
    var (x, y, z) = (0.0, 0.0, ArcheryTarget.eye - ArcheryTarget.underEye);
    var (vx, vy, vz) = (ahead * slopeX, ahead, ahead * slopeZ);
    final windX = wind.across / 10;
    final windY = wind.along / 10;
    final path = <double>[x, y, z];
    while (true) {
      final ax = vx - windX;
      final ay = vy - windY;
      final drag = _drag * math.sqrt(ax * ax + ay * ay + vz * vz);
      vx -= drag * ax * step;
      vy -= drag * ay * step;
      vz -= (drag * vz + _gravity) * step;
      final nextX = x + vx * step;
      final nextY = y + vy * step;
      final nextZ = z + vz * step;
      if (nextY >= far) {
        final part = (far - y) / (nextY - y);
        x += (nextX - x) * part;
        z += (nextZ - z) * part;
        path.addAll([x, far.toDouble(), z]);
        return ArcheryFlight._(
          target,
          Float64List.fromList(path),
          (x * 10000 + .5).floor(),
          ((z - ArcheryTarget.middle) * 10000 + .5).floor(),
        );
      }
      (x, y, z) = (nextX, nextY, nextZ);
      path.addAll([x, y, z]);
      if (z <= 0) {
        // Into the lawn before the target.
        return ArcheryFlight._(target, Float64List.fromList(path), null, null);
      }
    }
  }

  /// Seconds between two places of [path].
  static const step = 1 / 250;
  static const slowest = 18.0;
  static const fastest = 58.0;
  static const _gravity = 9.81;
  static const _drag = .0022;

  final ArcheryTarget target;

  /// x to the right, y toward the target and z up, in metres, again and again.
  final Float64List path;

  /// Where it meets the face from its middle, right and up, in tenths of a
  /// millimetre. Null when it fell short.
  final int? x;
  final int? z;

  int get steps => path.length ~/ 3 - 1;

  /// Seconds in the air.
  double get time => steps * step;

  int get points => x == null ? 0 : target.points(x!, z!);
  bool get isInnerTen => x != null && target.isInnerTen(x!, z!);

  /// It stays in the target, on the face or beside it.
  bool get isStopped =>
      x != null &&
      x!.abs() <= ArcheryTarget.stop * 10000 &&
      z!.abs() <= ArcheryTarget.stop * 10000;
}
