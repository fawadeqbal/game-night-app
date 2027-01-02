/// How an archer's hands move while the string is held, in millionths of the
/// distance. The same [seed] and time give the same on every phone and on the
/// server, so only whole numbers and plain sums are in it.
///
/// Shots from before 1.21 had livelier hands. They keep them, so that saved
/// games stay as they were: [ArcheryShot.hands] says which.
final class ArcherySway {
  const ArcherySway(this.seed) : much = null;

  /// Hands that are calm enough to aim with at every distance: they move by
  /// [much], a share of the target's rings in millionths of the distance.
  const ArcherySway.calm(this.seed, double this.much);

  final int seed;
  final double? much;

  /// The bow is at full draw after this many milliseconds, and the arms begin
  /// to tire after [steady]. After [longest] the string has to go.
  static const full = 900;
  static const steady = 3600;
  static const longest = 9000;

  /// Calm hands begin to tire after this.
  static const rested = 4500;

  /// Where the ring moves to, [ms] after the draw began.
  (int, int) at(int ms) {
    final much = _reach(ms);
    return (_along(0, ms, much), _along(1, ms, much));
  }

  /// Large while drawing, then calm, then larger all the time. Calm hands
  /// begin with none at all, so the sight doesn't jump when the string moves.
  double _reach(int ms) {
    if (much case final most?) {
      if (ms < full) return most * (ms / full);
      if (ms < rested) return most;
      return most * (1 + (ms - rested) / (longest - rested));
    }
    if (ms < full) return 2600 - 1300 * (ms / full);
    if (ms < steady) return 1300;
    return 1300 + 3200 * ((ms - steady) / (longest - steady));
  }

  int _along(int axis, int ms, double much) {
    final slow = _wave(axis * 2 + 1, ms, 1050);
    final quick = _wave(axis * 2 + 2, ms, 310);
    return ((slow * .82 + quick * .18) * much + .5).floor();
  }

  /// Goes smoothly from one random height to the next every [period] ms.
  double _wave(int line, int ms, int period) {
    final step = ms ~/ period;
    final t = (ms - step * period) / period;
    final a = _height(line, step);
    final b = _height(line, step + 1);
    return a + (b - a) * (t * t * (3 - 2 * t));
  }

  double _height(int line, int step) {
    var n = (seed % 2147483646 + line * 7919 + step * 104729) % 2147483646 + 1;
    for (var i = 0; i < 3; i++) {
      n = n * 48271 % 2147483647;
    }
    return n % 20001 / 10000 - 1;
  }
}
