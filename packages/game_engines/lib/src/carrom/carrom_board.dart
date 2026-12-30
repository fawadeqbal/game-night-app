import 'dart:math' as math;

/// The three kinds of piece. The stored form is the first letter.
enum CarromColor {
  white('w'),
  black('b'),
  queen('q');

  const CarromColor(this.code);

  final String code;

  static final _ofPiece = [
    for (final code in 'qwbwbwbbwbwbwwbwbwb'.split(''))
      values.firstWhere((color) => color.code == code),
  ];

  /// The colour of the piece numbered [id].
  static CarromColor of(int id) => _ofPiece[id];

  CarromColor get other => this == white ? black : white;

  /// The pieces of this colour, the lowest number first.
  List<int> get pieces => [
    for (final (id, color) in _ofPiece.indexed)
      if (color == this) id,
  ];
}

/// A piece on the board.
typedef CarromPiece = ({int id, double x, double y});

/// The board, 1000 by 1000 inside its frame, and where things lie on it. The
/// same as in the server's functions.
///
/// Players sit on its sides: 0 at the bottom, 1 left, 2 at the top, 3 right.
abstract final class CarromBoard {
  static const double size = 1000;
  static const double middle = 500;
  static const queen = 0;
  static const pieceRadius = 26.0;
  static const strikerRadius = 33.0;
  static const pocketRadius = 44.0;
  static const pockets = [
    (40.0, 40.0),
    (960.0, 40.0),
    (40.0, 960.0),
    (960.0, 960.0),
  ];

  /// The baseline of the player at the bottom.
  static const baseline = 860.0;
  static const baselineStart = 200.0;
  static const baselineEnd = 800.0;

  /// The red circles at both ends of a baseline.
  static const circleRadius = 30.0;

  /// The colours take turns round both rings (law 41).
  static const rack = <CarromPiece>[
    (id: 0, x: 500, y: 500),
    (id: 1, x: 500, y: 447.4),
    (id: 2, x: 545.6, y: 473.7),
    (id: 3, x: 545.6, y: 526.3),
    (id: 4, x: 500, y: 552.6),
    (id: 5, x: 454.4, y: 526.3),
    (id: 6, x: 454.4, y: 473.7),
    (id: 7, x: 545.6, y: 421.1),
    (id: 8, x: 591.1, y: 447.4),
    (id: 9, x: 545.6, y: 578.9),
    (id: 10, x: 500, y: 605.2),
    (id: 11, x: 408.9, y: 500),
    (id: 12, x: 408.9, y: 447.4),
    (id: 13, x: 500, y: 394.8),
    (id: 14, x: 591.1, y: 500),
    (id: 15, x: 591.1, y: 552.6),
    (id: 16, x: 454.4, y: 578.9),
    (id: 17, x: 408.9, y: 552.6),
    (id: 18, x: 454.4, y: 421.1),
  ];

  /// How it was until December 2026, for playing back games from then: in the
  /// outer ring these six lay in each other's places.
  static final oldRack = List<CarromPiece>.unmodifiable([
    for (final (:id, :x, :y) in rack)
      if (_swapped[id] case final other?)
        (id: id, x: rack[other].x, y: rack[other].y)
      else
        (id: id, x: x, y: y),
  ]);
  static const _swapped = {7: 13, 13: 7, 9: 15, 15: 9, 11: 17, 17: 11};

  /// A point as the player at the bottom sees it, for the player on [side].
  static (double, double) turned(double x, double y, int side) =>
      switch (side) {
        1 => (size - y, x),
        2 => (size - x, size - y),
        3 => (y, size - x),
        _ => (x, y),
      };

  /// The other way: a point on the board as the player on [side] sees it.
  static (double, double) seenFrom(double x, double y, int side) =>
      turned(x, y, (4 - side) % 4);

  /// Where the striker lies for [share] of the baseline of [side], 0 to 1.
  ///
  /// It covers a red circle fully or stays clear of it, so where it would
  /// cover a part it goes to the nearest place that is allowed.
  static (double, double) spotOn(double share, int side) {
    const clear = circleRadius + strikerRadius;
    const span = baselineEnd - baselineStart;
    var x = baselineStart + span * share.clamp(0, 1);
    if (x < baselineStart + clear) {
      x = x < baselineStart + clear / 2 ? baselineStart : baselineStart + clear;
    }
    if (x > baselineEnd - clear) {
      x = x > baselineEnd - clear / 2 ? baselineEnd : baselineEnd - clear;
    }
    return turned(rounded(x), baseline, side);
  }

  /// Whether the striker at ([x], [y]) lies as it may for the player on
  /// [side]: on their baseline, and on a red circle or clear of it.
  static bool isSpot(double x, double y, int side) {
    const clear = circleRadius + strikerRadius;
    final (along, line) = seenFrom(x, y, side);
    bool isAt(double spot) => (along - spot).abs() <= 1;
    return (line - baseline).abs() <= 1 &&
        (isAt(baselineStart) ||
            isAt(baselineEnd) ||
            along >= baselineStart + clear - 1 &&
                along <= baselineEnd - clear + 1);
  }

  /// Whether the striker would lie on a piece.
  static bool isTaken(List<CarromPiece> pieces, double x, double y) =>
      pieces.any((piece) => _near(piece, x, y, strikerRadius + pieceRadius));

  static bool _near(CarromPiece piece, double x, double y, double reach) {
    final across = piece.x - x;
    final down = piece.y - y;
    return across * across + down * down < reach * reach;
  }

  /// [pieces] with those of [ids] back on the board: in the middle, or on the
  /// nearest free spot in rings round it.
  static List<CarromPiece> placeBack(
    List<CarromPiece> pieces,
    Iterable<int> ids,
  ) {
    const rings = 9;
    const ringStep = 54;
    const apart = 2 * pieceRadius + 1;
    final all = [...pieces];
    Iterable<(double, double)> spots() sync* {
      for (var ring = 0; ring < rings; ring++) {
        final count = ring == 0 ? 1 : ring * 6;
        for (var at = 0; at < count; at++) {
          final turn = at / count * math.pi * 2;
          yield (
            rounded(middle + ring * ringStep * math.cos(turn)),
            rounded(middle + ring * ringStep * math.sin(turn)),
          );
        }
      }
    }

    for (final id in ids) {
      for (final (x, y) in spots()) {
        if (all.any((piece) => _near(piece, x, y, apart))) continue;
        all.add((id: id, x: x, y: y));
        break;
      }
    }
    return all;
  }

  /// To a tenth, as positions are stored.
  static double rounded(double value) => (value * 10 + .5).floorToDouble() / 10;

  static List<CarromPiece> readPieces(Object? list) => [
    for (final piece in list as List? ?? const <Object?>[])
      if (piece case [final num id, final num x, final num y])
        (id: id.toInt(), x: x.toDouble(), y: y.toDouble()),
  ];

  static List<List<num>> writePieces(List<CarromPiece> pieces) => [
    for (final (:id, :x, :y) in pieces) [id, x, y],
  ];
}
