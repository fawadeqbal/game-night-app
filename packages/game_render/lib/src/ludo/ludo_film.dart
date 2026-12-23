import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/ludo/ludo_plan.dart';

/// How far a move has come on the board.
enum LudoStage {
  /// The die is in the air.
  rolling,

  /// It lies still, or a piece hops along.
  going,

  /// The piece has landed on others, and they fly back.
  sentBack,

  /// Everything is where it will stay.
  done,
}

/// A roll or a move as the board shows it, from the board before it.
final class LudoFilm {
  LudoFilm(LudoEvent event)
    : _moved = event is LudoMoved ? event : null,
      _isLost = event is LudoRolled && event.choices.isEmpty;

  /// Until the die lies still.
  static const landing = Duration(milliseconds: 720);
  static const _out = Duration(milliseconds: 420);
  static const _hop = Duration(milliseconds: 175);
  static const _back = Duration(milliseconds: 620);
  static const _rest = Duration(milliseconds: 110);

  /// Time to read that nothing can go, that someone was sent back, and how it
  /// ended.
  static const _reading = Duration(milliseconds: 800);
  static const _readingMore = Duration(milliseconds: 450);
  static const _last = Duration(milliseconds: 1500);

  /// Null for a roll.
  final LudoMoved? _moved;

  /// A roll that nobody can use.
  final bool _isLost;

  int get _hops => switch (_moved) {
    null => 0,
    LudoMoved(from: LudoTrack.yard) => 1,
    LudoMoved(:final from, :final to) => to - from,
  };

  late final Duration _oneHop = _moved?.from == LudoTrack.yard ? _out : _hop;

  /// From when the die lies still, or the piece has arrived.
  late final Duration landed = _moved == null ? landing : _oneHop * _hops;

  late final Duration _over =
      landed + ((_moved?.captures.isEmpty ?? true) ? Duration.zero : _back);

  late final Duration total =
      _over +
      switch (_moved) {
        null => _isLost ? _reading : _rest,
        LudoMoved(isEnd: true) => _last,
        LudoMoved(captures: [_, ...]) ||
        LudoMoved(to: LudoTrack.home) => _readingMore,
        _ => _rest,
      };

  LudoStage stageAt(Duration time) => time < landed
      ? (_moved == null ? LudoStage.rolling : LudoStage.going)
      : time < _over
      ? LudoStage.sentBack
      : LudoStage.done;

  /// How many squares the piece has hopped by [time].
  int hopsAt(Duration time) => _hops == 0
      ? 0
      : (time.inMicroseconds ~/ _oneHop.inMicroseconds).clamp(0, _hops);

  /// Where every piece of [before] is at [time].
  Map<LudoPieceId, LudoSpot> spotsAt(LudoState before, Duration time) {
    final from = LudoPlan.spotsOf(before.seats);
    final moved = _moved;
    if (moved == null) return from;
    final to = LudoPlan.spotsOf(_after(before, moved));
    final walker = (seat: moved.seat, piece: moved.piece);
    final back = {
      for (final (:seat, :piece, step: _) in moved.captures)
        (seat: seat, piece: piece),
    };
    final flown = _share(time - landed, _back);
    // The others make room while the piece comes down.
    final eased = Curves.easeOut.transform(
      _share(time - (landed - _oneHop), _oneHop),
    );
    return {
      for (final MapEntry(key: id, value: start) in from.entries)
        id: id == walker
            ? _walked(before, moved, start, to[id]!, time)
            : back.contains(id)
            ? _between(start, to[id]!, Curves.easeInOut.transform(flown), 2.6)
            : _between(start, to[id]!, eased, 0),
    };
  }

  LudoSpot _walked(
    LudoState before,
    LudoMoved moved,
    LudoSpot start,
    LudoSpot end,
    Duration time,
  ) {
    final hop = hopsAt(time);
    if (hop >= _hops) return end;
    final corner = before.at(moved.seat)!.corner;
    LudoSpot after(int hops) => hops == 0
        ? start
        : hops == _hops
        ? end
        : LudoPlan.squareAt(corner, moved.from + hops);
    return _between(
      after(hop),
      after(hop + 1),
      _share(time - _oneHop * hop, _oneHop),
      moved.from == LudoTrack.yard ? 1.3 : .62,
    );
  }

  /// The board after [moved], for where everything ends up.
  static List<LudoSeat> _after(LudoState before, LudoMoved moved) => [
    for (final one in before.seats)
      one.copyWith(
        pieces: [
          for (final (piece, step) in one.pieces.indexed)
            if (one.seat == moved.seat && piece == moved.piece)
              moved.to
            else if (moved.captures.any(
              (c) => c.seat == one.seat && c.piece == piece,
            ))
              LudoTrack.yard
            else
              step,
        ],
      ),
  ];

  /// On the way from [a] to [b], [lift] squares up in the middle of it.
  static LudoSpot _between(LudoSpot a, LudoSpot b, double t, double lift) {
    double mix(double from, double to) => from + (to - from) * t;
    return (
      x: mix(a.x, b.x),
      y: mix(a.y, b.y),
      z: mix(a.z, b.z) + math.sin(math.pi * t) * lift,
      scale: mix(a.scale, b.scale),
    );
  }

  static double _share(Duration part, Duration whole) =>
      (part.inMicroseconds / whole.inMicroseconds).clamp(0, 1);
}
