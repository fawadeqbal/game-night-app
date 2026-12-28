import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Which shot an aim is for. A new board, a new turn or another shot of the
/// same player starts from the front.
typedef CarromTurnKey = ({int round, int from, int? seat});

/// How the player on this phone lines up their shot, as they see the board:
/// their own baseline is at the bottom.
@immutable
final class CarromAim {
  const CarromAim({
    required this.turn,
    this.share = .5,
    this.dx = 0,
    this.dy = -1,
    this.power = 0,
  });

  final CarromTurnKey? turn;

  /// Where the striker lies on the baseline, 0 to 1.
  final double share;

  /// The way it is aimed, one long. Up the board is less than 0.
  final double dx;
  final double dy;

  /// How far the power bar is pulled down.
  final double power;

  CarromAim copyWith({double? share, double? dx, double? dy, double? power}) =>
      CarromAim(
        turn: turn,
        share: share ?? this.share,
        dx: dx ?? this.dx,
        dy: dy ?? this.dy,
        power: power ?? this.power,
      );

  /// The same on the board, for a shooter on [side].
  CarromPose poseFrom(int side) {
    const middle = CarromBoard.middle;
    final (x, y) = CarromBoard.spotOn(share, side);
    final (toX, toY) = CarromBoard.turned(middle + dx, middle + dy, side);
    return (x: x, y: y, dx: toX - middle, dy: toY - middle, power: power);
  }
}

final carromAimProvider = NotifierProvider.autoDispose<CarromAims, CarromAim>(
  CarromAims.new,
);

final class CarromAims extends Notifier<CarromAim> {
  /// The flattest aim there is: a little up the board.
  static const _flattest = -.06;

  /// Touching this near to the striker or the line moves the striker.
  static const _grip = CarromBoard.strikerRadius + 12;
  static const _tail = 30.0;

  /// The finger that is down holds the striker, this far from its middle.
  double? _held;

  @override
  CarromAim build() => const CarromAim(turn: null);

  /// The aim for the shot that is up now. Someone who shoots again finds the
  /// striker where they left it.
  CarromAim on(PlayTable table, CarromState state) {
    final turn = (
      round: table.view.room.round,
      from: state.from,
      seat: state.turn,
    );
    if (this.state.turn == turn) return this.state;
    final isAgain = this.state.turn?.seat == turn.seat && state.game.streak > 0;
    return CarromAim(
      turn: turn,
      share: _freeNear(isAgain ? this.state.share : .5, state),
    );
  }

  /// The line goes straight to a piece at the player's own baseline, which is
  /// a foul.
  bool isBackHit(PlayTable table, CarromState state) {
    final side = state.game.sideOf(state.turn ?? 0);
    return CarromSight.of(
      on(table, state).poseFrom(side),
      state.pieces,
      side: side,
    ).isBackHit;
  }

  /// The place nearest to [share] that isn't on a piece.
  static double _freeNear(double share, CarromState state) {
    final side = state.game.sideOf(state.turn ?? 0);
    const steps = 60;
    for (var step = 0; step <= steps; step++) {
      for (final way in const [1, -1]) {
        final at = share + way * step / steps;
        if (at < 0 || at > 1) continue;
        final (x, y) = CarromBoard.spotOn(at, side);
        if (!CarromBoard.isTaken(state.pieces, x, y)) return at;
      }
    }
    return share;
  }

  void slide(PlayTable table, CarromState state, double share) =>
      this.state = on(table, state).copyWith(share: share.clamp(0, 1));

  void pull(PlayTable table, CarromState state, double power) =>
      this.state = on(table, state).copyWith(power: power);

  /// A finger on the board: on the striker or its line it moves the striker,
  /// anywhere else the line points at it.
  void touch(
    PlayTable table,
    CarromState state,
    double x,
    double y, {
    required bool isStart,
  }) {
    final aim = on(table, state);
    final (at, line) = CarromBoard.spotOn(aim.share, 0);
    if (isStart) {
      final isOnLine =
          (y - line).abs() < _grip &&
          x > CarromBoard.baselineStart - _tail &&
          x < CarromBoard.baselineEnd + _tail;
      _held = !isOnLine
          ? null
          : (x - at).abs() < _grip
          ? x - at
          : 0;
    }
    if (_held case final held?) {
      const length = CarromBoard.baselineEnd - CarromBoard.baselineStart;
      return slide(
        table,
        state,
        (x - held - CarromBoard.baselineStart) / length,
      );
    }
    final (dx, dy) = (x - at, y - line);
    if (dx * dx + dy * dy < _grip * _grip) return;
    this.state = _toward(aim, dx, dy);
  }

  /// Turns the line by so many degrees.
  void turn(PlayTable table, CarromState state, double degrees) {
    final aim = on(table, state);
    final angle = degrees * math.pi / 180;
    final (across, down) = (math.cos(angle), math.sin(angle));
    this.state = _toward(
      aim,
      aim.dx * across - aim.dy * down,
      aim.dx * down + aim.dy * across,
    );
  }

  static CarromAim _toward(CarromAim aim, double dx, double dy) {
    final length = math.sqrt(dx * dx + dy * dy);
    final (x, y) = (dx / length, dy / length);
    if (y <= _flattest) return aim.copyWith(dx: x, dy: y);
    final flat = math.sqrt(1 - _flattest * _flattest);
    return aim.copyWith(dx: x < 0 ? -flat : flat, dy: _flattest);
  }
}

/// An aim as phones tell each other about it. The web app sends the same.
abstract final class CarromAimSignal {
  static double _rounded(double value, int digits) =>
      double.parse(value.toStringAsFixed(digits));

  static Map<String, Object?> write(CarromPose pose, int seat) => {
    'seat': seat,
    'x': _rounded(pose.x, 1),
    'y': _rounded(pose.y, 1),
    'dx': _rounded(pose.dx, 3),
    'dy': _rounded(pose.dy, 3),
    'p': _rounded(pose.power, 2),
  };

  /// Null when it isn't from [seat], who is on turn on [side], or makes no
  /// sense.
  static CarromPose? read(
    Map<String, Object?>? aim, {
    required int seat,
    required int side,
  }) {
    if (aim case {'seat': final num from, 'x': final num x, 'y': final num y}
        when from == seat) {
      final (_, line) = CarromBoard.seenFrom(x.toDouble(), y.toDouble(), side);
      if ((line - CarromBoard.baseline).abs() > 1) return null;
      double number(String key) => switch (aim[key]) {
        final num value => value.toDouble(),
        _ => 0,
      };
      final (dx, dy) = (number('dx'), number('dy'));
      final length = math.sqrt(dx * dx + dy * dy);
      final isAiming = (length - 1).abs() < .1;
      return (
        x: x.toDouble(),
        y: y.toDouble(),
        dx: isAiming ? dx / length : 0,
        dy: isAiming ? dy / length : 0,
        power: isAiming ? number('p').clamp(0, 1) : 0,
      );
    }
    return null;
  }
}
