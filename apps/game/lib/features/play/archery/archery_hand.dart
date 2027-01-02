import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/archery/archery_aim.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What the player on this phone does with the bow. The screens under the
/// range only see [ArcheryGrip]: everything else changes on every frame.
enum ArcheryGrip { down, drawing, full }

final archeryHandProvider =
    NotifierProvider.autoDispose<ArcheryHand, ArcheryGrip>(ArcheryHand.new);

final class ArcheryHand extends Notifier<ArcheryGrip> {
  /// So far down a finger goes for full draw, in logical pixels.
  static const _reach = 110.0;
  static const _tellEvery = .1;

  ArcheryTurnKey? _turn;
  ArcheryAim _aim = const ArcheryAim(0, 0);
  int? _finger;
  Offset _from = Offset.zero;
  Offset _at = Offset.zero;
  double _since = 0;
  double _told = -1;

  @override
  ArcheryGrip build() => ArcheryGrip.down;

  bool get isDrawing => _finger != null;
  bool holds(int pointer) => _finger == pointer;

  /// The aim for the arrow that is up now.
  ArcheryAim on(PlayTable table, ArcheryState state) {
    final turn = archeryTurnOf(table, state);
    if (_turn != turn) {
      _turn = turn;
      _aim = ArcheryAim.restOf(state.air, state.target);
    }
    return _aim;
  }

  /// Milliseconds since the string began to move.
  int heldAt(double now) =>
      _finger == null ? 0 : ((now - _since) * 1000).round();

  bool hasToGo(double now) =>
      state == ArcheryGrip.full && heldAt(now) >= ArcherySway.longest;

  void take(
    PlayTable table,
    ArcheryState game,
    int pointer,
    Offset at,
    double now,
  ) {
    if (_finger != null) return;
    on(table, game);
    _finger = pointer;
    _from = _at = at;
    _since = now;
  }

  /// [much] is how far the aim goes for every pixel. Until the string is all
  /// the way back, down is for that.
  void move(
    PlayTable table,
    ArcheryState game,
    int pointer,
    Offset at,
    double much,
  ) {
    if (_finger != pointer) return;
    final by = at - _at;
    _at = at;
    final isFull = state == ArcheryGrip.full;
    _aim = on(
      table,
      game,
    ).moved(by.dx * much, isFull ? -by.dy * much : 0, game.target);
  }

  /// The string follows the finger, as fast as arms can. True at the moment it
  /// is all the way back.
  bool advance(PlayTable table, ArcheryState game, double now) {
    final time = heldAt(now) / ArcherySway.full;
    final far = (_at.dy - _from.dy) / _reach;
    final wanted = state == ArcheryGrip.full
        ? 1.0
        : math.min(time, far).clamp(0.0, 1.0);
    _aim = on(table, game).drawn(wanted);
    // The arms don't tire before they pull.
    if (wanted == 0) _since = now;
    if (now - _told >= _tellEvery) {
      _told = now;
      if (game.turn case final seat?) table.onAim?.call(_aim.write(seat));
    }
    final grip = wanted >= 1
        ? ArcheryGrip.full
        : wanted > 0
        ? ArcheryGrip.drawing
        : ArcheryGrip.down;
    final isNew = grip == ArcheryGrip.full && state != grip;
    if (state != grip) state = grip;
    return isNew;
  }

  /// The string goes. Null when it was hardly drawn: it is let down instead.
  ArcheryShot? release(PlayTable table, ArcheryState game, double now) {
    final shot = on(table, game).shotAt(heldAt(now));
    final isEnough = shot.pull >= ArcheryShot.leastPull;
    letDown();
    return isEnough ? shot : null;
  }

  void letDown() {
    _finger = null;
    _aim = _aim.drawn(0);
    if (state != ArcheryGrip.down) state = ArcheryGrip.down;
  }
}
