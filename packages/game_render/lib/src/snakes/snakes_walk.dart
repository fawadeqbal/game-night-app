import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/snakes/board_geometry.dart';

/// How far a move has come on the board.
enum SnakesStage {
  /// The die is on its way down.
  rolling,

  /// The pawn hops from square to square.
  walking,

  /// It stands at the foot of a ladder or on a snake's head, and goes on.
  carried,

  /// It is where it will stay.
  done,
}

/// Where a pawn is on the board. [lift] is how high it is, in shares of its
/// own height.
typedef PawnSpot = ({Offset at, double lift});

/// One move from the throw until the board is ready for the next one.
final class SnakesWalk {
  SnakesWalk(SnakesRoll roll) : move = roll.move, _isHome = roll.place != null;

  final SnakesMove move;
  final bool _isHome;

  /// From the throw until the die lies still.
  static const landing = Duration(milliseconds: 1000);
  static const _firstHop = Duration(milliseconds: 210);
  static const _hop = Duration(milliseconds: 175);
  static const _climb = Duration(milliseconds: 1100);
  static const _slide = Duration(milliseconds: 1500);

  /// To see what is about to happen, and to take in what did.
  static const _breath = Duration(milliseconds: 300);
  static const _reading = Duration(milliseconds: 450);
  static const _readingMore = Duration(milliseconds: 900);
  static const _cheering = Duration(milliseconds: 1300);

  late final _squares = [
    for (var at = move.from; at <= move.land; at++) centreOf(at),
  ];

  /// The squares it walks over.
  late final List<int> trail = [
    for (var at = move.from + 1; at <= move.land; at++) at,
  ];

  late final Duration _landed = trail.isEmpty
      ? landing
      : landing + _firstHop + _hop * (trail.length - 1);

  late final Duration _arrived =
      _landed +
      switch (move.via) {
        SnakesVia.ladder => _breath + _climb,
        SnakesVia.snake => _breath + _slide,
        null => Duration.zero,
      };

  late final Duration total =
      _arrived +
      _reading +
      (_isHome
          ? _cheering
          : move.isOver
          ? _readingMore
          : Duration.zero);

  /// The snake that bit, if one did.
  late final SnakeShape? _snake = move.via == SnakesVia.snake
      ? SnakesLevel.values
            .expand(snakesOf)
            .firstWhere((snake) => snake.head == move.land)
      : null;

  SnakesStage stageAt(Duration time) => time < landing
      ? SnakesStage.rolling
      : time < _landed
      ? SnakesStage.walking
      : time < _arrived
      ? SnakesStage.carried
      : SnakesStage.done;

  PawnSpot spotAt(Duration time) {
    switch (stageAt(time)) {
      case SnakesStage.rolling:
        return (at: _squares.first, lift: 0);
      case SnakesStage.walking:
        final walked = time - landing;
        final hops = walked < _firstHop
            ? _share(walked, _firstHop)
            : 1 + _share(walked - _firstHop, _hop);
        final hop = hops.floor().clamp(0, trail.length - 1);
        final part = hops - hop;
        return (
          at: Offset.lerp(_squares[hop], _squares[hop + 1], part)!,
          lift: math.sin(math.pi * part) * .55,
        );
      case SnakesStage.carried:
        final carried = time - _landed - _breath;
        if (carried <= Duration.zero) return (at: _squares.last, lift: 0);
        if (_snake case final snake?) {
          final part = _ease(_share(carried, _slide));
          return (at: snake.at(part), lift: .1);
        }
        final part = _ease(_share(carried, _climb));
        return (
          at: Offset.lerp(_squares.last, centreOf(move.to), part)!,
          lift: .08,
        );
      case SnakesStage.done:
        return (at: centreOf(move.to), lift: 0);
    }
  }

  static double _share(Duration part, Duration whole) =>
      part.inMicroseconds / whole.inMicroseconds;

  static double _ease(double t) =>
      Curves.easeInOutQuad.transform(t.clamp(0, 1));
}
