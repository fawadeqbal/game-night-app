import 'dart:convert';
import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

void main() {
  test('asked in JSON, the computer shoots the same', () {
    const engine = CarromEngine();
    var state = engine.start(const GameRules.carrom(), 2);
    for (var seed = 1; seed <= 4; seed++) {
      final question = CarromQuestion.ask(
        state,
        seed: seed,
        level: BotLevel.hard,
      );
      final sent = jsonDecode(jsonEncode(question)) as Map<String, Object?>;
      final stroke = engine.choose(state, Random(seed), level: BotLevel.hard);
      expect(CarromQuestion.answer(sent), stroke.shot!.toMap());
      state = engine.play(state, stroke).state;
    }
  });
}
