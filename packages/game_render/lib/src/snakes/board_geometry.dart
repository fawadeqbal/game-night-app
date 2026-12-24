import 'dart:math' as math;
import 'dart:ui';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The board is 1000 by 1000 of its own units, whatever its size on screen.
const boardUnits = 1000.0;
const tileUnits = 100.0;

/// The middle of a square. Square 0 is where the pawns wait, at the edge of
/// square 1.
Offset centreOf(int square) {
  if (square <= 0) return const Offset(50, 968);
  final row = (square - 1) ~/ 10;
  final at = (square - 1) % 10;
  final column = row.isEven ? at : 9 - at;
  return Offset(
    column * tileUnits + tileUnits / 2,
    (9 - row) * tileUnits + tileUnits / 2,
  );
}

/// Where a pawn stands on its square, from the middle, and how big it is there.
typedef PawnPlace = ({Offset at, double size});

/// A place for each of [count] pawns on one square, the ones at the back first.
/// They make themselves smaller, so that nobody's base stands on another's and
/// every head can be seen.
List<PawnPlace> spread(int count) {
  if (count <= 1) return const [(at: Offset.zero, size: 1)];
  final columns = count <= 4 ? 2 : 3;
  final rows = (count / columns).ceil();
  final size = switch ((columns, rows)) {
    (2, 1) => .78,
    (2, _) => .66,
    (_, 2) => .52,
    _ => .46,
  };
  final apart = _base * size;
  final deep = 48 * size;
  final inBack = count - (rows - 1) * columns;
  return [
    for (var row = 0; row < rows; row++)
      for (var at = 0; at < (row == 0 ? inBack : columns); at++)
        (
          at: Offset(
            (at - ((row == 0 ? inBack : columns) - 1) / 2) * apart,
            (row - (rows - 1) / 2) * deep,
          ),
          size: size,
        ),
  ];
}

/// How wide a pawn's base is, with a little room.
const double _base = 64;

/// The snakes of a level, the highest head first.
List<SnakeShape> snakesOf(SnakesLevel level) {
  final heads = SnakesBoard.snakes(level).entries.toList()
    ..sort((a, b) => b.key.compareTo(a.key));
  return [
    for (final (at, MapEntry(key: head, value: tail)) in heads.indexed)
      SnakeShape(head: head, tail: tail, index: at),
  ];
}

/// A blotch on a snake's back.
typedef SnakeMark = ({Offset at, double turn, double length, double width});

/// Where a snake lies: a wave from its head to its tail, thin at the neck and
/// fading to a fine tip.
final class SnakeShape {
  SnakeShape({required this.head, required this.tail, required this.index}) {
    final from = centreOf(head);
    final way = centreOf(tail) - from;
    final length = way.distance;
    final across = Offset(-way.dy, way.dx) / length;
    final waves = math.max(1.5, (length / 190 * 2).round() / 2 + .5);
    final swing =
        math.min(64, 22 + length * .07) * (index.isOdd ? 1 : -1).toDouble();
    spine = [
      for (var at = 0; at <= _steps; at++)
        () {
          final t = at / _steps;
          final calm = math.min(1, t / .14) * math.min(1, (1 - t) / .1);
          return from +
              way * t +
              across * (swing * math.sin(math.pi * waves * t) * calm);
        }(),
    ];
    _ribs = [
      for (var at = 0; at <= _steps; at++)
        () {
          final along =
              spine[math.min(_steps, at + 1)] - spine[math.max(0, at - 1)];
          return (
            along: along / along.distance,
            half: _widthAt(at / _steps) / 2,
          );
        }(),
    ];
  }

  static const _steps = 120;
  static const double width = 38;

  final int head;
  final int tail;

  /// Which snake of the board it is; it picks its skin.
  final int index;

  /// From head to tail.
  late final List<Offset> spine;
  late final List<({Offset along, double half})> _ribs;

  static double _widthAt(double t) {
    final neck = t < .02
        ? .78 - t / .02 * .16
        : .62 +
              .38 *
                  math
                      .min(1, math.pow((t - .02) / .3, .8).toDouble())
                      .toDouble();
    final taper = t > .42
        ? 1 - .93 * math.pow((t - .42) / .58, 1.25).toDouble()
        : 1.0;
    return width * neck * taper;
  }

  /// The way the head looks, in radians.
  double get gaze => (spine[0] - spine[4]).direction;

  /// How long the body is from the head to each point of [spine].
  late final List<double> _reach = () {
    final all = [0.0];
    for (var at = 1; at <= _steps; at++) {
      all.add(all.last + (spine[at] - spine[at - 1]).distance);
    }
    return all;
  }();

  /// A point [t] of the way down the snake, 0 to 1, measured along its body:
  /// whoever slides over it goes as fast through the bends as between them.
  Offset at(double t) {
    final far = t.clamp(0.0, 1.0) * _reach.last;
    final next = _reach.indexWhere((reach) => reach >= far).clamp(1, _steps);
    final from = _reach[next - 1];
    return Offset.lerp(
      spine[next - 1],
      spine[next],
      (far - from) / (_reach[next] - from),
    )!;
  }

  Offset _side(int at, double share) {
    final (:along, :half) = _ribs[at];
    return spine[at] + Offset(-along.dy, along.dx) * (half * share);
  }

  /// The part of the body between two lines along it. -1 is one edge, 1 the
  /// other.
  Path strip(double from, double to) => Path()
    ..addPolygon([
      for (var at = 1; at <= _steps; at++) _side(at, from),
      spine.last,
      for (var at = _steps; at >= 1; at--) _side(at, to),
    ], true);

  List<SnakeMark> get marks {
    final all = <SnakeMark>[];
    for (var t = .07; t < .93; t += .058) {
      final at = (t * _steps).round();
      final (:along, :half) = _ribs[at];
      all.add((
        at: _side(at, all.length.isOdd ? .12 : -.12),
        turn: along.direction,
        length: half * 1.05,
        width: half * .78,
      ));
    }
    return all;
  }
}
