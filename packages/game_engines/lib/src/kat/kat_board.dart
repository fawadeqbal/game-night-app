/// Points are numbered ring by ring from the outside in, clockwise from the
/// top left corner, eight to a ring. The smallest board is a grid of three by
/// three, numbered row by row. The same as the server's `kat_board`.
///
/// Sets of points are bits of an int, point 0 the lowest, so the computer can
/// look far ahead.
final class KatBoard {
  KatBoard._({
    required this.pieces,
    required this.points,
    required List<List<int>> mills,
    required List<(int, int)> lines,
  }) : lines = List.unmodifiable(lines),
       mills = List.unmodifiable(mills) {
    for (final (a, b) in lines) {
      _near[a] |= 1 << b;
      _near[b] |= 1 << a;
    }
    for (final mill in mills) {
      final bits = mill.fold(0, (bits, point) => bits | 1 << point);
      millBits.add(bits);
      for (final point in mill) {
        _through[point].add(bits);
      }
    }
  }

  factory KatBoard._rings(
    int pieces, {
    required int rings,
    required double edge,
    required double step,
    bool hasCorners = false,
  }) {
    final points = <(double, double)>[];
    final lines = <(int, int)>[];
    final mills = <List<int>>[];
    const middle = 500.0;
    for (var ring = 0; ring < rings; ring++) {
      final near = edge + step * ring;
      final far = 1000 - near;
      final first = ring * 8;
      points.addAll([
        (near, near),
        (middle, near),
        (far, near),
        (far, middle),
        (far, far),
        (middle, far),
        (near, far),
        (near, middle),
      ]);
      for (var at = 0; at < 8; at++) {
        lines.add((first + at, first + (at + 1) % 8));
        final isJoined = at.isOdd || hasCorners;
        if (isJoined && ring + 1 < rings) {
          lines.add((first + at, first + 8 + at));
        }
        if (at.isEven) {
          mills.add([first + at, first + at + 1, first + (at + 2) % 8]);
        }
      }
    }
    if (rings == 3) {
      for (var at = 0; at < 8; at++) {
        if (at.isOdd || hasCorners) mills.add([at, 8 + at, 16 + at]);
      }
    }
    return KatBoard._(
      pieces: pieces,
      points: points,
      mills: mills,
      lines: lines,
    );
  }

  factory KatBoard._grid() {
    const at = [150.0, 500.0, 850.0];
    const mills = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    return KatBoard._(
      pieces: 3,
      points: [
        for (final y in at)
          for (final x in at) (x, y),
      ],
      mills: mills,
      lines: [
        for (final [a, b, c] in mills) ...[(a, b), (b, c)],
      ],
    );
  }

  /// The board for [pieces] pieces each: 3, 6, 9 or 12.
  factory KatBoard.of(int pieces) => switch (pieces) {
    3 => _three,
    6 => _six,
    12 => _twelve,
    _ => _nine,
  };

  static final _three = KatBoard._grid();
  static final _six = KatBoard._rings(6, rings: 2, edge: 110, step: 210);
  static final _nine = KatBoard._rings(9, rings: 3, edge: 90, step: 140);
  static final _twelve = KatBoard._rings(
    12,
    rings: 3,
    edge: 90,
    step: 140,
    hasCorners: true,
  );

  /// The middle of the smallest board, where the first piece may not go.
  static const middle = 4;

  final int pieces;

  /// Where every point is on a board of 1000 by 1000.
  final List<(double, double)> points;

  /// The lines a piece moves along, from point to point.
  final List<(int, int)> lines;

  /// Every line of three.
  final List<List<int>> mills;
  final List<int> millBits = [];

  late final List<int> _near = List.filled(points.length, 0);
  late final List<List<int>> _through = [for (final _ in points) []];

  /// A point as players write it down: letters from the left and numbers from
  /// the bottom, such as "a7".
  String nameOf(int point) {
    final (x, y) = points[point];
    final across = {for (final (x, _) in points) x}.toList()..sort();
    final down = {for (final (_, y) in points) y}.toList()..sort();
    return '${'abcdefg'[across.indexOf(x)]}${down.length - down.indexOf(y)}';
  }

  int get size => points.length;
  int get everyPoint => (1 << size) - 1;

  /// The points next to [point].
  int near(int point) => _near[point];

  /// How many whole lines of [pieces] go through [point].
  int millsAt(int point, int pieces) {
    var count = 0;
    for (final mill in _through[point]) {
      if (mill & pieces == mill) count++;
    }
    return count;
  }

  /// Whether a line through [point] has all its other points in [pieces].
  bool completes(int point, int pieces) =>
      millsAt(point, pieces | 1 << point) > 0;
}

int countBits(int bits) {
  var left = bits;
  var count = 0;
  while (left != 0) {
    left &= left - 1;
    count++;
  }
  return count;
}

/// The points in [bits], the lowest first.
Iterable<int> pointsIn(int bits) sync* {
  for (var left = bits, point = 0; left != 0; left >>= 1, point++) {
    if (left & 1 == 1) yield point;
  }
}
