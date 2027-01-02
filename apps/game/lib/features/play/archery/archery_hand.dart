import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/archery/archery_aim.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What the player on this phone does with the bow. The screens under the
/// range only see [ArcheryGrip]: everything else changes on every frame.
enum ArcheryGrip { down, drawing, full }

/// What came of letting go of the bar.
enum ArcheryRelease {
  /// The string goes, or will as soon as it is all the way back.
  shoots,

  /// It was hardly pulled, so nothing was meant by it.
  nothing,

  /// It was let go halfway.
  tooSoon,
}

final archeryHandProvider =
    NotifierProvider.autoDispose<ArcheryHand, ArcheryGrip>(ArcheryHand.new);

/// Aiming and drawing are two things here, each with a finger of its own, as
/// in Carrom. The sight stays where it was left, also for the next arrow at
/// the same distance, so a miss is put right from there.
final class ArcheryHand extends Notifier<ArcheryGrip> {
  /// The bar is all the way down here. The last bit of it doesn't matter.
  static const _enough = .92;

  /// Less than this was a touch and no pull.
  static const _touched = .15;

  /// Milliseconds that arms need for the whole string.
  static const _quickest = 550;
  static const _tellEvery = .1;

  ArcheryTurnKey? _turn;
  ArcheryAim _aim = const ArcheryAim(0, 0);
  final _left = <({int game, int round, int? seat}), ArcheryAim>{};

  int? _finger;
  Offset _at = Offset.zero;

  // The bar: where the knob is, and since when the string moves.
  double? _knob;
  double _since = 0;

  /// It was let go all the way down while the string was still coming.
  bool _isLetGo = false;
  double _told = -1;
  ArcheryAim? _toldAim;

  @override
  ArcheryGrip build() => ArcheryGrip.down;

  bool get isDrawing => _knob != null;
  bool get isAiming => _finger != null;

  /// The bar was pulled in this game.
  bool hasPulled = false;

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
  int heldAt(double now) => _knob == null ? 0 : ((now - _since) * 1000).round();

  /// Arms can't hold it any longer.
  bool isSpent(double now) => heldAt(now) >= ArcherySway.longest;

  /// It goes by itself, as it was let go before the string was there.
  bool get goesNow => _isLetGo && state == ArcheryGrip.full;

  void take(int pointer, Offset at) {
    if (_finger != null) return;
    _finger = pointer;
    _at = at;
  }

  /// [much] is how far the sight goes for every pixel.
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
    nudge(table, game, by * much);
  }

  void lift(int pointer) {
    if (_finger == pointer) _finger = null;
  }

  /// Moves the sight [by] so much to the right and down.
  void nudge(PlayTable table, ArcheryState game, Offset by) =>
      _aim = on(table, game).moved(by.dx, -by.dy, game.target);

  /// The knob is [knob] of the way down, 0 to 1.
  void pull(PlayTable table, ArcheryState game, double knob, double now) {
    if (_knob == null) {
      // After tired arms the finger has to come off the bar first.
      if (knob > 0) return;
      on(table, game);
      _since = now;
      _isLetGo = false;
    }
    _knob = knob;
  }

  ArcheryRelease letGo() {
    final knob = _knob;
    if (knob == null) return ArcheryRelease.nothing;
    if (knob >= _enough) {
      hasPulled = true;
      _isLetGo = true;
      return ArcheryRelease.shoots;
    }
    letDown();
    return knob < _touched ? ArcheryRelease.nothing : ArcheryRelease.tooSoon;
  }

  /// The string follows the knob, as fast as arms can. True at the moment it
  /// is all the way back.
  bool advance(PlayTable table, ArcheryState game, double now) {
    final knob = _knob;
    final wanted = knob == null
        ? 0.0
        : math.min(heldAt(now) / _quickest, knob / _enough).clamp(0.0, 1.0);
    _aim = on(table, game).drawn(wanted);
    // The arms don't tire before they pull.
    if (knob != null && wanted == 0) _since = now;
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

  /// The string goes.
  ArcheryShot release(PlayTable table, ArcheryState game, double now) {
    final shot = on(table, game).shotAt(heldAt(now));
    final turn = _turn!;
    _left[(game: turn.game, round: turn.round, seat: turn.seat)] = _aim.drawn(
      0,
    );
    _finger = null;
    letDown();
    return shot;
  }

  /// Lets the string down without an arrow.
  void letDown() {
    _knob = null;
    _isLetGo = false;
    _aim = _aim.drawn(0);
    if (state != ArcheryGrip.down) state = ArcheryGrip.down;
  }
}
