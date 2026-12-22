import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Where a move is: what lies on the board, and the piece in the air.
typedef KatFrame = ({int light, int dark, KatFlight? flight});

/// A piece on its way. Without a [from] it comes from its player, without a
/// [to] it goes to whoever took it.
typedef KatFlight = ({
  KatSide side,
  int? from,
  int? to,

  /// How far it is, 0 to 1.
  double part,

  /// How high, in board units of a thousandth.
  double lift,
});

/// A move as the board shows it: the piece goes, the row lights up, and what
/// it takes leaves the board one after the other.
final class KatFilm {
  KatFilm({
    required this.mine,
    required this.theirs,
    required this.side,
    required this.move,
    this.hasFlown = false,
    this.showsStep = true,
    this.isEnd = false,
    bool isWatched = false,
  }) : _pause = isWatched && move != null && move.takes.isNotEmpty
           ? _look
           : Duration.zero;

  /// What [event] did, told backward from the board after it.
  factory KatFilm.of(KatEvent event) {
    final KatEvent(:turn, :position) = event;
    final side = position.side.other;
    final move = turn?.move;
    var mine = position.of(side);
    if (move != null) {
      mine &= ~(1 << move.to);
      if (move.from case final from?) mine |= 1 << from;
    }
    return KatFilm(
      mine: mine,
      theirs: [for (final point in move?.takes ?? const <int>[]) 1 << point]
          .fold(position.of(side.other), (all, bit) => all | bit),
      side: side,
      move: move,
      hasFlown: turn?.hasFlown ?? false,
      isEnd: event.end != null,
      isWatched: true,
    );
  }

  static const _place = Duration(milliseconds: 380);
  static const _slide = Duration(milliseconds: 260);
  static const _fly = Duration(milliseconds: 420);
  static const _take = Duration(milliseconds: 420);

  /// Time to see the row before its prize goes.
  static const _look = Duration(milliseconds: 450);
  static const _rest = Duration(milliseconds: 120);

  /// Time to read how it ended.
  static const _last = Duration(milliseconds: 1500);

  /// The pieces before the move: of who makes it, and of the other.
  final int mine;
  final int theirs;
  final KatSide side;

  /// Null when the players ended it without one.
  final KatMove? move;
  final bool hasFlown;

  /// False when the piece is there already and only takes.
  final bool showsStep;
  final bool isEnd;
  final Duration _pause;

  Duration get _step => switch (move) {
    null => Duration.zero,
    _ when !showsStep => Duration.zero,
    KatMove(from: null) => _place,
    _ => hasFlown ? _fly : _slide,
  };

  /// From when the piece is where it goes, and its rows are closed.
  Duration get landing => _step;

  Duration get total =>
      _step +
      _pause +
      _take * (move?.takes.length ?? 0) +
      (isEnd ? _last : _rest);

  KatFrame at(Duration time) {
    final move = this.move;
    if (move == null) return _frame(mine, theirs, null);
    final KatMove(:from, :to, :takes) = move;
    final left = from == null ? mine : mine & ~(1 << from);
    if (time < _step) {
      final part = _share(time, _step);
      return _frame(left, theirs, (
        side: side,
        from: from,
        to: to,
        part: Curves.easeInOutQuad.transform(part),
        lift:
            math.sin(math.pi * part) *
            (from == null
                ? 160
                : hasFlown
                ? 140
                : 0),
      ));
    }
    final there = left | 1 << to;
    var others = theirs;
    var since = time - _step - _pause;
    for (final taken in takes) {
      if (since < Duration.zero) break;
      others &= ~(1 << taken);
      if (since < _take) {
        final part = _share(since, _take);
        return _frame(there, others, (
          side: side.other,
          from: taken,
          to: null,
          part: Curves.easeInOutQuad.transform(part),
          lift: math.sin(math.pi * part) * 90,
        ));
      }
      since -= _take;
    }
    return _frame(there, others, null);
  }

  KatFrame _frame(int mine, int theirs, KatFlight? flight) =>
      side == KatSide.light
      ? (light: mine, dark: theirs, flight: flight)
      : (light: theirs, dark: mine, flight: flight);

  static double _share(Duration part, Duration whole) =>
      part.inMicroseconds / whole.inMicroseconds;
}
