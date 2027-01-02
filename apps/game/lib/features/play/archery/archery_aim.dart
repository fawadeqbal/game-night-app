import 'package:flutter/foundation.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Which arrow an aim is for.
typedef ArcheryTurnKey = ({int game, int round, int arrow, int? seat});

ArcheryTurnKey archeryTurnOf(PlayTable table, ArcheryState state) => (
  game: table.view.room.round,
  round: state.isDeciding ? -1 : state.round,
  arrow: state.arrow,
  seat: state.turn,
);

/// Where the ring is without the sway, from the middle of the face in
/// millionths of the distance, and how far the string is drawn, 0 to 1.
@immutable
final class ArcheryAim {
  const ArcheryAim(this.x, this.y, [this.pull = 0]);

  /// Nobody finds the middle already in the ring: the bow comes up somewhere
  /// beside it. It is the same for everyone who shoots this arrow.
  factory ArcheryAim.restOf(ArcheryAir air, ArcheryTarget target) {
    final radius = target.radius * 1000000 / target.distance;
    final seed = air.seed;
    final across = (seed % 1999) / 999 - 1;
    final down = (seed ~/ 1999 % 1999) / 1998;
    return ArcheryAim(across * radius * .35, -(.2 + .25 * down) * radius);
  }

  final double x;
  final double y;
  final double pull;

  /// Moved by a finger, and never so far that the sight leaves the range.
  ArcheryAim moved(double dx, double dy, ArcheryTarget target) {
    final most = (target.radius * 1250000 / target.distance).clamp(
      0.0,
      ArcheryShot.widest.toDouble(),
    );
    return ArcheryAim(
      (x + dx).clamp(-most, most),
      (y + dy).clamp(-most, most),
      pull,
    );
  }

  ArcheryAim drawn(double pull) => ArcheryAim(x, y, pull);

  /// The string only goes from full draw.
  ArcheryShot shotAt(int held) => ArcheryShot(
    x: x.round(),
    y: y.round(),
    held: held.clamp(0, ArcherySway.longest),
  );

  @override
  bool operator ==(Object other) =>
      other is ArcheryAim && other.x == x && other.y == y && other.pull == pull;

  @override
  int get hashCode => Object.hash(x, y, pull);

  /// As phones tell each other about it.
  Map<String, Object?> write(int seat) => {
    'seat': seat,
    'x': x.round(),
    'y': y.round(),
    'p': double.parse(pull.toStringAsFixed(2)),
  };

  /// Null when it isn't from [seat], who is on turn, or makes no sense.
  static ArcheryAim? read(Map<String, Object?>? aim, {required int? seat}) {
    if (aim
        case {
          'seat': final num from,
          'x': final num x,
          'y': final num y,
          'p': final num pull,
        }
        when from == seat) {
      const most = ArcheryShot.widest;
      return ArcheryAim(
        x.toDouble().clamp(-most, most).toDouble(),
        y.toDouble().clamp(-most, most).toDouble(),
        pull.toDouble().clamp(0, 1).toDouble(),
      );
    }
    return null;
  }

  static ArcheryAim lerp(ArcheryAim a, ArcheryAim b, double t) => ArcheryAim(
    a.x + (b.x - a.x) * t,
    a.y + (b.y - a.y) * t,
    a.pull + (b.pull - a.pull) * t,
  );
}
