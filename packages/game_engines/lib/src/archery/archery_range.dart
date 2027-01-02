import 'dart:math' as math;

/// A target at a distance: how big its face is, and how far over the line of
/// sight the bow has to point there.
///
/// Archers set their sight for every distance, so the middle of the ring on
/// the middle of the face is a ten at full draw and without wind.
final class ArcheryTarget {
  const ArcheryTarget._(this.distance, this.ring, this.lift);

  /// For [distance], one of [near] or [far].
  factory ArcheryTarget.at(int distance) =>
      _all.firstWhere((one) => one.distance == distance);

  static const near = [10, 15, 20, 25, 30, 35];
  static const far = [40, 50, 60, 70, 80, 90];

  /// The server has the same numbers.
  static const _all = [
    ArcheryTarget._(10, .03, 27149),
    ArcheryTarget._(15, .03, 30719),
    ArcheryTarget._(20, .03, 36411),
    ArcheryTarget._(25, .03, 43029),
    ArcheryTarget._(30, .03, 50179),
    ArcheryTarget._(35, .03, 57694),
    ArcheryTarget._(40, .061, 65496),
    ArcheryTarget._(50, .061, 81814),
    ArcheryTarget._(60, .061, 98992),
    ArcheryTarget._(70, .061, 117017),
    ArcheryTarget._(80, .061, 135928),
    ArcheryTarget._(90, .061, 155800),
  ];

  static Iterable<ArcheryTarget> get all => _all;

  /// Metres from the line to the face.
  final int distance;

  /// How wide each of the ten rings is, in metres.
  final double ring;

  /// Millionths: how much the bow points over the eye's line.
  final int lift;

  double get radius => ring * 10;

  /// How high the eye and the middle of the face are, and how far under the
  /// eye the arrow lies.
  static const eye = 1.62;
  static const middle = 1.3;
  static const underEye = .12;

  /// Half the side of the square that stops arrows.
  static const stop = .665;

  /// The points for an arrow ([x], [z]) from the middle, in tenths of a
  /// millimetre. One that touches the line has the better ring.
  int points(int x, int z) {
    final off = distanceOf(x, z) - shaft;
    if (off <= 0) return 10;
    final rings = (off / (ring * 10000)).ceil();
    return rings > 10 ? 0 : 11 - rings;
  }

  /// Inside the small ring in the ten, which decides between equals.
  bool isInnerTen(int x, int z) => distanceOf(x, z) - shaft <= ring * 10000 / 2;

  /// Half as thick as an arrow, in tenths of a millimetre.
  static const shaft = 27;

  static double distanceOf(int x, int z) =>
      math.sqrt((x * x + z * z).toDouble());
}
