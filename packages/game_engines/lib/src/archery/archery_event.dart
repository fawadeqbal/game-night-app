import 'package:gn_game_engines/src/archery/archery_flight.dart';
import 'package:gn_game_engines/src/archery/archery_range.dart';
import 'package:gn_game_engines/src/archery/archery_state.dart';

/// An arrow as the screens show it: the shot, the air it flew through, and
/// where the referee says it went. [toMap] and [ArcheryEvent.fromMap] are the
/// server's form.
final class ArcheryEvent {
  const ArcheryEvent({
    required this.shot,
    required this.air,
    required this.number,
    required this.arrow,
  });

  factory ArcheryEvent.fromMap(Map<String, Object?> map) => ArcheryEvent(
    shot: shotIn(map),
    air: ArcheryAir.fromMap(map),
    number: (map['n'] as num?)?.toInt() ?? 1,
    arrow: ArcheryArrow.fromMap(map),
  );

  /// Whether [map] is one.
  static bool isIn(Map<String, Object?>? map) =>
      map?['d'] is num && map?['seed'] is num;

  /// What was done with the bow. Null when the time ran out.
  static ArcheryShot? shotIn(Map<String, Object?> map) => switch (map['mv']) {
    {'x': final num x, 'y': final num y, 't': final num held} &&
        final Map<Object?, Object?> move =>
      ArcheryShot(
        x: x.toInt(),
        y: y.toInt(),
        held: held.toInt(),
        pull: (move['pull'] as num?)?.toInt() ?? 1000,
        hands: (move['h'] as num?)?.toInt() ?? ArcheryShot.lively,
      ),
    _ => null,
  };

  static Map<String, Object?> writeShot(ArcheryShot shot) => {
    'x': shot.x,
    'y': shot.y,
    't': shot.held,
    'pull': shot.pull,
    if (shot.hands != ArcheryShot.lively) 'h': shot.hands,
  };

  final ArcheryShot? shot;
  final ArcheryAir air;

  /// Which arrow of its round it was.
  final int number;
  final ArcheryArrow arrow;

  ArcheryTarget get target => ArcheryTarget.at(arrow.distance);

  /// The way it went, for the screens. Every phone works out the same one.
  ArcheryFlight? get flight => shot == null
      ? null
      : ArcheryFlight.of(shot!, target: target, wind: air.wind, seed: air.seed);

  Map<String, Object?> toMap() => {
    'mv': shot == null ? null : writeShot(shot!),
    ...air.toMap(),
    'n': number,
    ...arrow.toMap(),
  };
}
