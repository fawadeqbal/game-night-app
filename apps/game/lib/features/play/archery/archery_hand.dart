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

/// One finger does it all, anywhere on the range: down draws the bow, then it
/// aims, and the arrow goes when it is lifted. The sight stays where it was
/// left for the next arrow at the same distance, so a miss is put right from
/// there.
final class ArcheryHand extends Notifier<ArcheryGrip> {
  /// So far down a finger goes for full draw, in logical pixels.
  static const _reach = 100.0;

  /// Less than this was a touch and no pull.
  static const _touched = 15.0;

  /// Milliseconds that arms need for the whole string.
  static const _quickest = 550;
  static const _tellEvery = .1;

  ArcheryTurnKey? _turn;
  ArcheryAim _aim = const ArcheryAim(0, 0);
  final _left = <({int game, int round, int? seat}), ArcheryAim>{};

  int? _finger;
  Offset _from = Offset.zero;
  Offset _at = Offset.zero;
  double _since = 0;
  double _told = -1;
  ArcheryAim? _toldAim;

  @override
  ArcheryGrip build() => ArcheryGrip.down;

  bool get isDrawing => _finger != null;
  bool holds(int pointer) => _finger == pointer;

  /// The aim for the arrow that is up now.
  ArcheryAim on(PlayTable table, ArcheryState state) {
    final turn = archeryTurnOf(table, state);
    if (_turn != turn) {
      _turn = turn;
      _aim =
          _left[(game: turn.game, round: turn.round, seat: turn.seat)] ??
          ArcheryAim.restOf(state.air, state.target);
    }
    return _aim;
  }

  /// Milliseconds since the string began to move.
  int heldAt(double now) =>
      _finger == null ? 0 : ((now - _since) * 1000).round();

  /// Arms can't hold it any longer.
  bool isSpent(double now) => heldAt(now) >= ArcherySway.longest;

  void take(int pointer, Offset at, double now) {
    if (_finger != null) return;
    _finger = pointer;
    _from = _at = at;
    _since = now;
  }

  /// [much] is how far the sight goes for every pixel. Until the string is all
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
    final far = (_at.dy - _from.dy) / _reach;
    final wanted = _finger == null
        ? 0.0
        : state == ArcheryGrip.full
        ? 1.0
        : math.min(heldAt(now) / _quickest, far).clamp(0.0, 1.0);
    _aim = on(table, game).drawn(wanted);
    // The arms don't tire before they pull.
    if (_finger != null && wanted == 0) _since = now;
    if (now - _told >= _tellEvery && _aim != _toldAim) {
      _told = now;
      _toldAim = _aim;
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

  /// It was pulled, but not all the way.
  bool get isTooSoon =>
      state != ArcheryGrip.full && _at.dy - _from.dy > _touched;

  /// The string goes. Null when it wasn't all the way back: then it is let
  /// down, and nothing is lost.
  ArcheryShot? release(PlayTable table, ArcheryState game, double now) {
    final shot = on(table, game).shotAt(heldAt(now));
    final isReady = state == ArcheryGrip.full;
    if (isReady) {
      final turn = _turn!;
      _left[(game: turn.game, round: turn.round, seat: turn.seat)] = _aim.drawn(
        0,
      );
    }
    letDown();
    return isReady ? shot : null;
  }

  /// Lets the string down without an arrow. The finger has to come off the
  /// range before it can draw again.
  void letDown() {
    _finger = null;
    _aim = _aim.drawn(0);
    if (state != ArcheryGrip.down) state = ArcheryGrip.down;
  }
}
