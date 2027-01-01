import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

void main() {
  for (final engine in <CardEngine<GameState, Object?>>[
    const RungEngine(),
    const CallBreakEngine(),
    const BluffEngine(),
  ]) {
    test('speed of ${engine.kind}', () {
      final random = Random(1);
      final took = <int>[];
      for (var game = 0; game < 4; game++) {
        var state = engine.deal(engine.start(GameRules.of(engine.kind), 4), random);
        while (state.turn != null) {
          final watch = Stopwatch()..start();
          final move = engine.choose(state, random, level: BotLevel.hard);
          took.add(watch.elapsedMicroseconds);
          state = engine.play(state, move).state;
        }
      }
      took.sort();
      // ignore: avoid_print
      print('SPEED ${engine.kind} n=${took.length} median=${took[took.length ~/ 2]}us p95=${took[took.length * 95 ~/ 100]}us max=${took.last}us');
    });
  }
}
