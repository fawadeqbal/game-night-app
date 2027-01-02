import 'dart:math' as math;
import 'dart:ui';

import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/archery/archery_camera.dart';
import 'package:gn_game_render/src/archery/archery_scene.dart';
import 'package:gn_game_render/src/archery/arrow_paint.dart';

double _ease(double t, [double from = 0, double to = 1]) {
  final u = ((t - from) / (to - from)).clamp(0.0, 1.0);
  return u * u * (3 - 2 * u);
}

double _mix(double a, double b, double t) => a + (b - a) * t;

/// Between two views, so that it looks equally fast all the way.
double _mixView(double a, double b, double t) =>
    math.exp(_mix(math.log(a), math.log(b), t));

/// What an archer at the line sees of the target at [target]'s distance.
final class ArcheryStand {
  const ArcheryStand(this.target, {required this.wind, this.stuck = const []});

  final ArcheryTarget target;

  /// To the right, in metres a second.
  final double wind;
  final List<StuckArrow> stuck;

  /// The view at full draw. The face takes a third of a phone's width.
  double get closeView =>
      2 * math.atan(target.radius / (target.distance * .36) / .46);

  /// Before that.
  double get openView => (closeView * 4.2).clamp(.40, .84);

  /// The range as the archer aims ([x], [y]) from the middle in millionths of
  /// the distance, the sway in it, with the string drawn [pull] 0 to 1.
  ArcheryScene aiming({
    required double x,
    required double y,
    required double pull,
    required double time,
    double tired = 0,
  }) {
    final close = _ease(pull, .1, 1);
    final down = (ArcheryTarget.middle - ArcheryTarget.eye) / target.distance;
    final raise = _ease(pull, 0, .35);
    return ArcheryScene(
      distance: target.distance.toDouble(),
      wind: wind,
      time: time,
      at: const (0, 0, ArcheryTarget.eye),
      turn: math.atan(x / 1000000),
      tilt: math.atan(down + y / 1000000),
      view: _mixView(openView, closeView, close),
      soft: close * .55,
      stuck: stuck,
      bow: BowPose(
        pull: pull,
        size: _mix(.94, 1.12, close),
        slip: Offset(
          _mix(.02, 0, raise) + math.sin(time * 1.1) * .002,
          _mix(.07, 0, raise) + math.sin(time * 1.7) * .003,
        ),
        lean: _mix(.10, 0, raise),
      ),
      isAiming: pull >= .35,
      tired: tired,
    );
  }
}

/// An arrow from the string to the target, with the eye behind it.
final class ArcheryFilm {
  ArcheryFilm({
    required this.stand,
    required this.flight,
    required this.seat,
    required this.fromX,
    required this.fromY,
    required this.fromPull,
  }) : _last = flight.path.length - 3;

  final ArcheryStand stand;
  final ArcheryFlight flight;
  final int seat;

  /// Where the ring was when the string went, and how far it was drawn.
  final double fromX;
  final double fromY;
  final double fromPull;

  final int _last;

  /// Seconds that the arrow is shown in the air for. A little slower than
  /// real, and not much longer for the far targets.
  double get airTime => .62 + flight.time * .72;

  /// The eye stays at the target for a while.
  static const look = 1.9;
  double get length => airTime + look;

  Spot _placeAt(double seconds) {
    final at = seconds / ArcheryFlight.step;
    final path = flight.path;
    final n = math.min(at.floor(), _last ~/ 3 - 1);
    final part = at - n;
    double along(int k) {
      final a = path[n * 3 + k];
      return a + (path[n * 3 + 3 + k] - a) * part;
    }

    return (along(0), along(1), along(2));
  }

  Spot _wayAt(double seconds) {
    final n = math.min((seconds / ArcheryFlight.step).floor(), _last ~/ 3 - 2);
    final path = flight.path;
    final x = path[n * 3 + 3] - path[n * 3];
    final y = path[n * 3 + 4] - path[n * 3 + 1];
    final z = path[n * 3 + 5] - path[n * 3 + 2];
    final long = math.sqrt(x * x + y * y + z * z);
    return (x / long, y / long, z / long);
  }

  /// The arrow that is left in the target. Null when it isn't in it.
  StuckArrow? stuckAt(double since) => !flight.isStopped
      ? null
      : StuckArrow(
          x: flight.x! / 10000,
          z: flight.z! / 10000,
          way: _wayAt(flight.time),
          seat: seat,
          shake: since > 1.2
              ? 0
              : math.sin(since * 92) * .045 * math.exp(-since * 5.5),
        );

  /// The range [seconds] after the string went, in a box of [size].
  ArcheryScene at(double seconds, Size size, {required double time}) {
    final far = stand.target.distance.toDouble();
    final u = (seconds / airTime).clamp(0.0, 1.0);
    final since = math.max(0.0, seconds - airTime);
    final now = flight.time * u;
    final head = _placeAt(now);
    final way = _wayAt(now);
    final tail = (
      head.$1 - way.$1 * ArrowPaint.length * .9,
      head.$2 - way.$2 * ArrowPaint.length * .9,
      head.$3 - way.$3 * ArrowPaint.length * .9,
    );

    // The eye comes after it, and stops where the face fills the width.
    const endView = .86;
    final wide =
        math.tan(ArcheryPaint.viewFor(size, endView) / 2) *
        size.width /
        size.height;
    final stop = (stand.target.radius * 1.18 / wide).clamp(1.25, 3.4);
    final end = flight.x == null ? flight.path[_last + 1] + .8 : far;
    final gap = _mix(1.7, stop, _ease(u, .55, 1));
    final behind = math.max(0.0, math.min(tail.$2, end) + .74 - gap);
    final close = _ease(u, .5, 1);
    final push = _ease(since, 0, look) * .14 * stop;
    final hitX = (flight.x ?? 0) / 10000;
    final hitZ = (flight.z ?? -6000) / 10000;
    final inside = flight.isStopped;
    final endX = inside ? hitX * .35 + stop * .15 : head.$1 * .5;
    final endZ = ArcheryTarget.middle + (inside ? hitZ * .35 : 0) + stop * .07;
    final away = _ease(behind, 0, 3);
    final eye = (
      _mix(_mix(0, tail.$1 + .05, away), endX, close),
      behind + push,
      // Arrows come down from high up on the long range. It stays with them.
      _mix(
        _mix(ArcheryTarget.eye, tail.$3 + .17, away),
        endZ,
        _ease(u, .74, 1),
      ),
    );

    // It looks where the archer looked, then past the arrow at the target.
    final down = (ArcheryTarget.middle - ArcheryTarget.eye) / far;
    final startTurn = math.atan(fromX / 1000000);
    final startTilt = math.atan(down + fromY / 1000000);
    final goal = (
      inside ? _mix(head.$1 * .6, hitX * .3, close) : head.$1 * .5,
      far,
      inside
          ? _mix(_mix(head.$3, 1.3, u), 1.3 + hitZ * .3, close)
          : _mix(head.$3, math.max(.7, head.$3), close),
    );
    final (goalTurn, goalTilt) = ArcheryCamera.toward(eye, goal);
    final found = _ease(u, .02, .42);
    final knock = inside
        ? math.exp(-since * 9) * math.sin(since * 70) * (since > 0 ? 1 : 0)
        : 0.0;
    final pull = fromPull.clamp(0.0, 1.0);
    final startView = stand.aiming(x: 0, y: 0, pull: pull, time: 0).view;
    final wobble = math.exp(-now * 7) * .022;
    final soft = _mix(
      _mix(.55 * pull, .18, _ease(u, 0, .3)),
      .85,
      _ease(u, .72, 1),
    );
    final done = since > 0 ? stuckAt(since) : null;
    return ArcheryScene(
      distance: far,
      wind: stand.wind,
      time: time,
      at: eye,
      turn: _mix(startTurn, goalTurn, found) + knock * .003,
      tilt: _mix(startTilt, goalTilt, found) + knock * .006,
      view: _mixView(startView, endView, _ease(u, .03, .5)),
      roll: knock * .003,
      soft: soft,
      stuck: [...stand.stuck, ?done],
      flying: done != null || (since > 0 && !inside && flight.x != null)
          ? null
          : (
              tail: tail,
              way: (
                way.$1 + math.sin(now * 90) * wobble,
                way.$2,
                way.$3 + math.cos(now * 74) * wobble * .6,
              ),
              spin: now * 34,
              seat: seat,
            ),
      bow: u > .3
          ? null
          : BowPose(
              pull: pull,
              hasArrow: false,
              size: _mix(1.12, 1.5, _ease(u, .04, .3)),
              slip: Offset(
                -.02 * _ease(u, 0, .1),
                .95 * _ease(u, .05, .3) + math.sin(seconds * 130) * .004,
              ),
              lean: -.06 * _ease(u, 0, .12),
            ),
    );
  }
}
