import 'dart:math';

import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/ludo/ludo_state.dart';
import 'package:gn_game_engines/src/ludo/ludo_track.dart';

/// How the computer chooses a piece: it looks at the board after each choice
/// and takes the one that leaves its side best off.
final class LudoBrain {
  const LudoBrain(this._random, this._level);

  final Random _random;
  final BotLevel _level;

  /// How often an easy player doesn't think at all.
  static const _careless = .6;

  /// How far a medium player's judgement is off, at most.
  static const double _doubt = 14;

  static const double _out = 14;
  static const double _safe = 5;
  static const double _inLane = 8;
  static const double _home = 16;
  static const double _again = 9;

  /// One of [choices], each with the board it leads to.
  int best(LudoState state, Map<int, LudoState> choices) {
    final pieces = choices.keys.toList();
    if (pieces.length == 1 ||
        (_level == BotLevel.easy && _random.nextDouble() < _careless)) {
      return pieces[_random.nextInt(pieces.length)];
    }
    final me = state.at(state.turn)!;
    var best = pieces.first;
    var most = double.negativeInfinity;
    for (final MapEntry(key: piece, value: after) in choices.entries) {
      if (after.winner != null) return piece;
      var worth = _worth(after, me);
      if (after.turn == state.turn) worth += _again;
      if (_level != BotLevel.hard) worth += _random.nextDouble() * _doubt;
      if (worth > most) (most, best) = (worth, piece);
    }
    return best;
  }

  /// The pieces of [me] and a partner, less those of the strongest opponent
  /// and a part of the others'.
  double _worth(LudoState state, LudoSeat me) {
    var mine = 0.0;
    final theirs = <double>[];
    for (final one in state.seats) {
      final isMine = state.areTogether(one, me);
      var worth = 0.0;
      for (final step in one.pieces) {
        worth += _worthOf(one.corner, step);
        // Only a good player sees danger coming.
        if (isMine && _level != BotLevel.easy) {
          worth -= _danger(state, one, step) * (step + _out);
        }
      }
      isMine ? mine += worth : theirs.add(worth);
    }
    theirs.sort((a, b) => b.compareTo(a));
    for (final (at, worth) in theirs.indexed) {
      mine -= worth / (at + 1);
    }
    return mine;
  }

  static double _worthOf(int corner, int step) => switch (step) {
    LudoTrack.yard => 0,
    LudoTrack.home => step + _out + _inLane + _home,
    > LudoTrack.lastOnTrack => step + _out + _inLane,
    _ => step + _out + (LudoTrack.isSafe(corner, step) ? _safe : 0),
  };

  /// The chance that a piece of [owner] on [step] is sent back before its side
  /// is on turn again.
  static double _danger(LudoState state, LudoSeat owner, int step) {
    if (LudoTrack.isSafe(owner.corner, step)) return 0;
    final square = LudoTrack.squareOf(owner.corner, step)!;
    var spared = 1.0;
    for (final other in state.seats) {
      if (state.areTogether(owner, other)) continue;
      final faces = <int>{};
      for (final from in other.pieces) {
        final there = LudoTrack.squareOf(other.corner, from);
        if (there == null) continue;
        final gap = (square - there) % LudoTrack.squares;
        if (gap > 0 && gap < 12 && from + gap <= LudoTrack.lastOnTrack) {
          faces.add(gap);
        }
      }
      // One face of six, or a six and then one.
      final near = faces.where((gap) => gap <= 6).length / 6;
      final far = faces.where((gap) => gap > 6).length / 36;
      spared *= 1 - min(1, near + far);
    }
    return 1 - spared;
  }
}
