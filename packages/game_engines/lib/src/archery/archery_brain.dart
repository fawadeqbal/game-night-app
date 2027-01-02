import 'dart:math' as math;

import 'package:gn_game_engines/src/archery/archery_flight.dart';
import 'package:gn_game_engines/src/archery/archery_state.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// How the computer shoots. It knows the wind and its own hands, and is off by
/// as much as its level. The server's `archery_bot_shot` does the same.
final class ArcheryBrain {
  const ArcheryBrain(this.random, this.level);

  final math.Random random;
  final BotLevel level;

  /// How far off it mostly is, in rings.
  double get _off => switch (level) {
    BotLevel.easy => 4.2,
    BotLevel.medium => 2.5,
    BotLevel.hard => 1.1,
  };

  ArcheryShot choose(ArcheryState state) {
    final target = state.target;
    final held = 1400 + random.nextInt(1900);
    final plain = ArcheryFlight.of(
      ArcheryShot(x: 0, y: 0, held: held),
      target: target,
      wind: state.air.wind,
      seed: state.air.seed,
    );
    final ring = target.ring * 10000;
    int aim(int? landed) {
      final goal = (_bell() * _off * ring).round() - (landed ?? 0);
      return (goal * 100 / target.distance).round();
    }

    return ArcheryShot(x: aim(plain.x), y: aim(plain.z), held: held);
  }

  /// Mostly near 0, and rarely over 2 either way.
  double _bell() {
    var sum = -6.0;
    for (var i = 0; i < 12; i++) {
      sum += random.nextDouble();
    }
    return sum * .72;
  }
}
