import 'dart:math' as math;
import 'dart:ui';

import 'package:game_night/features/play/archery/archery_aim.dart';
import 'package:game_night/features/play/archery/archery_game.dart';
import 'package:game_night/features/play/archery/archery_hand.dart';
import 'package:game_night/features/play/archery/archery_show.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// What the archer at the line sees while nothing flies. It works things out
/// once for as long as the room stays as it is, since it is asked on every
/// frame.
final class ArcheryEye {
  /// Seconds for the eye to come to the target when a turn begins.
  static const _raise = .65;

  RoomSnapshot? _readFrom;
  late ArcheryState _state;
  ArcheryStand? _stand;
  Offset? _drift;

  /// Whose arrow the eye came to the target for, and since when.
  ArcheryTurnKey? _upFor;
  double _upFrom = 0;

  // How another player lines up, as it comes in, and as it is drawn.
  ArcheryAim? _theirs;
  double? _theirPullFrom;

  /// Another player lines up now.
  bool get isFollowing => _theirs != null;

  void forgetTheirs() {
    _theirs = null;
    _theirPullFrom = null;
  }

  ArcheryState stateOf(PlayTable table) {
    final snapshot = table.view.snapshot;
    if (!identical(snapshot, _readFrom)) {
      _readFrom = snapshot;
      _state = ArcheryGame.stateOf(table);
      _stand = null;
    }
    return _state;
  }

  /// The target with the arrows in it, and where the wind takes the next one.
  /// Only the near targets show that: far out it is the archer's to judge.
  ArcheryStand standOf(ArcheryState state) {
    if (_stand case final stand?) return stand;
    final landed = state.rules.isFar
        ? null
        : ArcheryFlight.of(
            const ArcheryShot(x: 0, y: 0, held: 0),
            target: state.target,
            wind: state.air.wind,
            seed: state.air.seed,
          );
    final much = 100 / state.target.distance;
    _drift = landed?.x == null
        ? null
        : Offset(landed!.x! * much, landed.z! * much);
    return _stand = ArcheryShow.standOf(state);
  }

  /// How far the eye has come to the target, 0 to 1. It starts again for every
  /// arrow, once the last one is [isOver].
  double nearFor(ArcheryTurnKey turn, double now, {required bool isOver}) {
    if (turn != _upFor && isOver) {
      _upFor = turn;
      _upFrom = now;
    }
    return ((now - _upFrom) / _raise).clamp(0.0, 1.0);
  }

  /// Millionths of the distance for every pixel of a screen of [size].
  double pixelOn(Size size, ArcheryState state) {
    final view = ArcheryPaint.viewFor(size, standOf(state).closeView);
    return 2 * math.tan(view / 2) / size.height * 1000000;
  }

  /// The view of the player on this phone, or with [isMine] false that of
  /// whoever lines up on another one.
  ArcheryScene look(
    PlayTable table,
    ArcheryHand hand,
    double now,
    double near, {
    required bool isMine,
  }) {
    final state = stateOf(table);
    if (isMine) {
      return _sight(
        state,
        hand.on(table, state),
        hand.heldAt(now),
        now,
        near,
        hasDrift: true,
      );
    }
    final told = ArcheryAim.read(table.aim.value, seat: state.turn);
    if (told == null || table.isMyTurn) {
      forgetTheirs();
      final rest = ArcheryAim.restOf(state.air, state.target);
      return _sight(state, rest, 0, now, near);
    }
    final theirs = ArcheryAim.lerp(_theirs ?? told, told, .22);
    _theirs = theirs;
    _theirPullFrom = told.pull == 0 ? null : _theirPullFrom ?? now;
    final held = ((now - (_theirPullFrom ?? now)) * 1000).round();
    return _sight(state, theirs, held, now, near);
  }

  ArcheryScene _sight(
    ArcheryState state,
    ArcheryAim aim,
    int held,
    double now,
    double near, {
    bool hasDrift = false,
  }) {
    final stand = standOf(state);
    final (swayX, swayY) = aim.pull == 0
        ? (0, 0)
        : ArcheryShot.swayOf(state.target, state.air.seed).at(held);
    const tires = ArcherySway.longest - ArcherySway.rested;
    return stand.aiming(
      x: aim.x + swayX,
      y: aim.y + swayY,
      pull: aim.pull,
      time: now,
      near: near,
      drift: hasDrift ? _drift : null,
      tired: ((held - ArcherySway.rested) / tires).clamp(0, 1),
    );
  }
}
