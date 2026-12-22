import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/carrom/carrom_sight.dart';

/// Something round on the board: where it is, and how much of it. That is
/// less than all while it drops into a pocket or comes back.
typedef CarromSpot = ({double x, double y, double part});

/// What the board shows at one moment of a [CarromFilm].
typedef CarromFrame = ({
  Map<int, CarromSpot> pieces,

  /// Null once it is in a pocket.
  CarromSpot? striker,

  /// The line of the shot, before it leaves.
  CarromPose? pose,
});

/// A turn as the board shows it: maybe how the shooter lines it up, the shot
/// from the striker leaving until everything lies still, and then the pieces
/// that come back.
final class CarromFilm {
  CarromFilm(this.event, {this.side = 0, this.hasLead = false})
    : _run = switch (event.stroke.shot) {
        null => null,
        final shot => CarromPhysics.run(event.before, shot, hasFrames: true),
      };

  static const _lineUp = Duration(milliseconds: 400);
  static const _swing = Duration(milliseconds: 500);
  static const _pull = Duration(milliseconds: 500);

  /// How long a piece takes to drop into a pocket or to come back.
  static const _drop = Duration(milliseconds: 220);

  /// Before pieces come back.
  static const _look = Duration(milliseconds: 350);

  /// Time to read what happened.
  static const _rest = Duration(milliseconds: 650);
  static const _longRest = Duration(milliseconds: 1300);

  /// How long the board that was won stays up.
  static const winTime = Duration(milliseconds: 2300);

  final CarromEvent event;

  /// Where the shooter sits.
  final int side;

  /// Whether the shooter lines it up first: for a computer player, and for a
  /// game that is played back.
  final bool hasLead;
  final CarromRun? _run;

  Duration get _lead =>
      hasLead && _run != null ? _lineUp + _swing + _pull : Duration.zero;

  /// From when everything lies still.
  Duration get landing => _lead + (_run?.time ?? Duration.zero);

  /// From when the board that was won is up.
  Duration get winning => landing + _rest;

  Duration get total {
    final verdict = event.verdict;
    if (verdict.winner != null) return winning + winTime;
    final isLong =
        _run == null ||
        verdict.foul != null ||
        verdict.illegal != null ||
        verdict.returned.isNotEmpty;
    return landing + (isLong ? _longRest : _rest);
  }

  /// What there is to hear and feel, each with when.
  late final List<(Duration, CarromMoment)> moments = [
    for (final moment in _run?.moments ?? const <CarromMoment>[])
      (_lead + _timeOf(moment.step), moment),
  ];

  static Duration _timeOf(int step) =>
      Duration(microseconds: step * 1000000 ~/ CarromPhysics.stepsPerSecond);

  static double _share(Duration part, Duration whole) =>
      (part.inMicroseconds / whole.inMicroseconds).clamp(0, 1);

  CarromFrame at(Duration time) {
    final run = _run;
    if (run == null) return (pieces: _back(time), striker: null, pose: null);
    if (time < _lead) return _aiming(time);
    if (time >= landing + _look) {
      return (
        pieces: _back(time),
        striker: _strikerIn(run, landing - _lead),
        pose: null,
      );
    }
    final since = time - _lead;
    return (
      pieces: {
        for (final (at, piece) in event.before.indexed)
          piece.id: ?_spot(run, at + 1, piece.id, since),
      },
      striker: _strikerIn(run, since),
      pose: null,
    );
  }

  CarromSpot? _strikerIn(CarromRun run, Duration since) =>
      _spot(run, 0, null, since);

  /// Where number [at] of the run is, between the two frames around [since].
  CarromSpot? _spot(CarromRun run, int at, int? id, Duration since) {
    final frames = run.frames;
    final now = since.inMicroseconds / 1000000 * CarromRun.framesPerSecond;
    final index = math.min(now.floor(), frames.length - 1);
    final next = math.min(index + 1, frames.length - 1);
    final x = frames[index][2 * at];
    if (x.isNaN) return _dropping(id, since);
    final y = frames[index][2 * at + 1];
    final nextX = frames[next][2 * at];
    if (nextX.isNaN) return (x: x, y: y, part: 1);
    final part = (now - index).clamp(0.0, 1.0);
    return (
      x: x + (nextX - x) * part,
      y: y + (frames[next][2 * at + 1] - y) * part,
      part: 1,
    );
  }

  CarromSpot? _dropping(int? id, Duration since) {
    for (final moment in _run!.moments) {
      if (moment is! CarromPocketed || moment.id != id) continue;
      final gone = _share(since - _timeOf(moment.step), _drop);
      if (gone >= 1) return null;
      final (x, y) = CarromBoard.pockets[moment.pocket];
      return (x: x, y: y, part: 1 - gone);
    }
    return null;
  }

  /// The board after it, with the pieces that came back coming up.
  Map<int, CarromSpot> _back(Duration time) {
    final part = _share(time - landing - _look, _drop);
    final returned = event.verdict.returned.toSet();
    return {
      for (final (:id, :x, :y) in event.stroke.board)
        id: (x: x, y: y, part: returned.contains(id) ? part : 1),
    };
  }

  /// The striker is put down, the line swings round to the shot, and the
  /// power goes up.
  CarromFrame _aiming(Duration time) {
    final shot = event.stroke.shot!;
    final (upX, upY) = CarromBoard.turned(
      CarromBoard.middle,
      CarromBoard.middle - 1,
      side,
    );
    final up = (upX - CarromBoard.middle, upY - CarromBoard.middle);
    final way = (shot.vx / shot.speed, shot.vy / shot.speed);
    final swing = Curves.easeInOut.transform(_share(time - _lineUp, _swing));
    final dx = up.$1 + (way.$1 - up.$1) * swing;
    final dy = up.$2 + (way.$2 - up.$2) * swing;
    final length = math.sqrt(dx * dx + dy * dy);
    final pull = Curves.easeOut.transform(
      _share(time - _lineUp - _swing, _pull),
    );
    return (
      pieces: {
        for (final (:id, :x, :y) in event.before) id: (x: x, y: y, part: 1),
      },
      striker: (x: shot.x, y: shot.y, part: 1),
      pose: (
        x: shot.x,
        y: shot.y,
        dx: dx / length,
        dy: dy / length,
        power: shot.speed / CarromShot.fastest * pull,
      ),
    );
  }
}
