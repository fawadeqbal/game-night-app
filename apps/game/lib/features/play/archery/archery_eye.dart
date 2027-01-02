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
  /// Seconds for the archer to come to the line when a turn begins, for the
  /// target to go back to its next place, and for the bow to come up and down.
  static const _coming = .55;
  static const _walking = 1.5;
  static const _raising = .3;
  static const _lowering = .45;

  /// Seconds for the string to go back without an arrow.
  static const _letting = .25;

  /// A wind that moves the arrow by less than this share of a ring is no matter.
  static const _slight = .6;

  RoomSnapshot? _readFrom;
  late ArcheryState _state;
  ArcheryStand? _stand;
  late int _lean;

  /// Whose arrow the archer came to the line for, and since when.
  ArcheryTurnKey? _readyFor;
  double _readyFrom = 0;

  /// How far away the last target was, and since when this one goes back.
  int? _last;
  int? _walksFrom;
  double _walkedFrom = 0;

  /// How far the bow is up and its string is drawn, as it looks.
  double _up = 0;
  double _pull = 0;
  double _drawnAt = 0;

  // How another player lines up, as it comes in, and as it is drawn.
  ArcheryAim? _theirs;
  double? _theirPullFrom;

  /// Another player lines up now.
  bool get isFollowing => _theirs != null;

  /// The bow goes up or down, or the target goes back.
  bool isMoving(double now) =>
      _up > 0 || now - _readyFrom < _coming || _walksFrom != null;

  void forgetTheirs() {
    _theirs = null;
    _theirPullFrom = null;
  }

  /// An arrow goes, and the next one starts with the bow low.
  void lower() {
    forgetTheirs();
    _up = _pull = 0;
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

  /// The target with the arrows in it.
  ArcheryStand standOf(ArcheryState state) {
    if (_stand case final stand?) return stand;
    final landed =
        ArcheryFlight.of(
          const ArcheryShot(x: 0, y: 0, held: 0),
          target: state.target,
          wind: state.air.wind,
          seed: state.air.seed,
        ).x ??
        0;
    _lean = landed.abs() < state.target.ring * 10000 * _slight
        ? 0
        : -landed.sign;
    return _stand = ArcheryShow.standOf(state);
  }

  /// To which side of the middle to aim, as the wind blows: -1 is left, and 0
  /// where it hardly moves the arrow.
  int leanOn(ArcheryState state) {
    standOf(state);
    return _lean;
  }

  /// A new arrow begins for [turn], unless the last one is still shown.
  void begin(ArcheryTurnKey turn, ArcheryState state, double now) {
    if (turn == _readyFor) return;
    _readyFor = turn;
    _readyFrom = now;
    final far = state.target.distance;
    if (_last != null && _last != far) {
      _walksFrom = _last;
      _walkedFrom = now;
    }
    _last = far;
  }

  /// Millionths of the distance for every pixel of a screen of [size].
  double pixelOn(Size size, ArcheryState state) =>
      2 * standOf(state).handReach / size.height;

  /// The view of the player on this phone, or with [isMine] false that of
  /// whoever lines up on another one.
  ArcheryScene look(
    PlayTable table,
    ArcheryHand hand,
    double now, {
    required bool isMine,
  }) {
    final state = stateOf(table);
    if (isMine) {
      return _sight(
        state,
        hand.on(table, state),
        hand.heldAt(now),
        now,
        isUp: hand.isDrawing,
      );
    }
    final told = ArcheryAim.read(table.aim.value, seat: state.turn);
    if (told == null || table.isMyTurn) {
      forgetTheirs();
      final rest = ArcheryAim.restOf(state.air, state.target);
      return _sight(state, rest, 0, now, isUp: false);
    }
    final theirs = ArcheryAim.lerp(_theirs ?? told, told, .22);
    _theirs = theirs;
    _theirPullFrom = told.pull == 0 ? null : _theirPullFrom ?? now;
    final held = ((now - (_theirPullFrom ?? now)) * 1000).round();
    return _sight(state, theirs, held, now, isUp: told.pull > 0);
  }

  ArcheryScene _sight(
    ArcheryState state,
    ArcheryAim aim,
    int held,
    double now, {
    required bool isUp,
  }) {
    final stand = standOf(state);
    final since = (now - _drawnAt).clamp(0.0, .1);
    _drawnAt = now;
    _up = (_up + since / (isUp ? _raising : -_lowering)).clamp(0.0, 1.0);
    _pull = math.max(aim.pull, _pull - since / _letting);
    final walked = ((now - _walkedFrom) / _walking).clamp(0.0, 1.0);
    if (walked == 1) _walksFrom = null;
    final (swayX, swayY) = aim.pull == 0
        ? (0, 0)
        : ArcheryShot.swayOf(state.target, state.air.seed).at(held);
    const tires = ArcherySway.longest - ArcherySway.rested;
    return stand.aiming(
      x: aim.x + swayX,
      y: aim.y + swayY,
      up: _up,
      pull: _pull,
      time: now,
      ready: ((now - _readyFrom) / _coming).clamp(0, 1),
      tired: ((held - ArcherySway.rested) / tires).clamp(0, 1),
      from: _walksFrom,
      walked: walked,
    );
  }
}
