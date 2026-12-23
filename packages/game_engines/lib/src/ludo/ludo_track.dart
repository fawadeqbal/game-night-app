/// The way round a Ludo board, the same for every corner.
///
/// A piece counts its own steps: [yard] before a six brings it out, 0 on its
/// start square, up to [lastOnTrack] on the squares everyone shares, then up
/// its own lane to [home]. Corners go clockwise from the bottom left.
abstract final class LudoTrack {
  static const corners = 4;

  /// The squares everyone shares.
  static const squares = 52;
  static const _perCorner = squares ~/ corners;

  static const yard = -1;
  static const start = 0;
  static const lastOnTrack = 50;
  static const home = 56;

  /// From the start square of a corner to its star.
  static const _star = 8;

  static bool isOnTrack(int step) => step >= start && step <= lastOnTrack;

  /// The shared square under a piece of [corner]. Null in the yard, in the
  /// lane and at home, where nobody else comes.
  static int? squareOf(int corner, int step) =>
      isOnTrack(step) ? (corner * _perCorner + step) % squares : null;

  /// The start squares and the stars.
  static bool isSafeSquare(int square) =>
      square % _perCorner == start || square % _perCorner == _star;

  /// Whether nobody can send a piece of [corner] back from [step].
  static bool isSafe(int corner, int step) => switch (squareOf(corner, step)) {
    null => true,
    final square => isSafeSquare(square),
  };

  /// Where [face] takes a piece from [step]. Null when it can't go: only a six
  /// leaves the yard, and home needs the exact number.
  static int? after(int step, int face) {
    if (step == yard) return face == 6 ? start : null;
    final to = step + face;
    return step == home || to > home ? null : to;
  }

  /// The corners [players] people sit in. Two sit across from each other.
  static List<int> cornersFor(int players) =>
      players == 2 ? const [0, 2] : [for (var at = 0; at < players; at++) at];
}
