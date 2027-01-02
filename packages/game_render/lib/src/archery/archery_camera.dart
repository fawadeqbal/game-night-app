import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// A place on the range: metres to the right, toward the target, and up.
typedef Spot = (double x, double y, double z);

/// The eye that looks over the range. It always stands upright.
final class ArcheryCamera {
  ArcheryCamera({
    required this.at,
    required this.frame,
    required this.middle,
    required this.view,
    this.turn = 0,
    this.tilt = 0,
    this.roll = 0,
  }) : _sinTurn = math.sin(turn),
       _cosTurn = math.cos(turn),
       _sinTilt = math.sin(tilt),
       _cosTilt = math.cos(tilt),
       _scale = frame.height / 2 / math.tan(view / 2);

  final Spot at;

  /// To the right and up from straight down the range, in radians.
  final double turn;
  final double tilt;
  final double roll;

  /// How much of the range is in [frame] from top to bottom, in radians.
  final double view;

  /// What is drawn into, and what in it is straight ahead.
  final Rect frame;
  final Offset middle;

  final double _sinTurn, _cosTurn, _sinTilt, _cosTilt, _scale;

  /// Nearer than this is beside the eye or behind it.
  static const nearest = .12;

  /// Pixels for a metre at a metre away.
  double get scale => _scale;

  /// How far ahead of the eye [spot] is.
  double depth(Spot spot) {
    final x = spot.$1 - at.$1;
    final y = spot.$2 - at.$2;
    final z = spot.$3 - at.$3;
    return (y * _cosTurn + x * _sinTurn) * _cosTilt + z * _sinTilt;
  }

  /// Where [spot] is in the picture. What is too near is taken as far enough.
  Offset show(Spot spot) {
    final x = spot.$1 - at.$1;
    final y = spot.$2 - at.$2;
    final z = spot.$3 - at.$3;
    final ahead = y * _cosTurn + x * _sinTurn;
    final right = x * _cosTurn - y * _sinTurn;
    final far = math.max(nearest, ahead * _cosTilt + z * _sinTilt);
    final up = z * _cosTilt - ahead * _sinTilt;
    return Offset(
      middle.dx + right / far * _scale,
      middle.dy - up / far * _scale,
    );
  }

  /// The same as [show] for many at once: three numbers for each of [spots],
  /// and two for each of [places].
  void showAll(Float32List spots, Float32List places) {
    final (x0, y0, z0) = at;
    for (var n = 0, k = 0; n < places.length; n += 2, k += 3) {
      final x = spots[k] - x0;
      final y = spots[k + 1] - y0;
      final z = spots[k + 2] - z0;
      final ahead = y * _cosTurn + x * _sinTurn;
      final deep = ahead * _cosTilt + z * _sinTilt;
      final much = _scale / (deep > nearest ? deep : nearest);
      places[n] = middle.dx + (x * _cosTurn - y * _sinTurn) * much;
      places[n + 1] = middle.dy - (z * _cosTilt - ahead * _sinTilt) * much;
    }
  }

  /// The camera that looks at [spot] from [at].
  static (double turn, double tilt) toward(Spot at, Spot spot) {
    final x = spot.$1 - at.$1;
    final y = spot.$2 - at.$2;
    final z = spot.$3 - at.$3;
    return (math.atan2(x, y), math.atan2(z, math.sqrt(x * x + y * y)));
  }
}
