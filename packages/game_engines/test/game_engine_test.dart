import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

/// A tiny made-up game to test the interface: first to 3 points wins.
final class _CountTo3 implements GameEngine<Map<String, int>, String> {
  @override
  GameKind get kind => GameKind.doubleSix;

  @override
  Map<String, int> initial(
    List<String> playerIds, {
    Map<String, Object?> rules = const {},
  }) => {for (final id in playerIds) id: 0};

  @override
  Iterable<String> legalActions(Map<String, int> state) => state.keys;

  @override
  Map<String, int> apply(Map<String, int> state, String action) {
    if (!state.containsKey(action)) throw ArgumentError(action);
    return {...state, action: state[action]! + 1};
  }

  @override
  Placing? outcome(Map<String, int> state) {
    final winner = state.entries.where((e) => e.value >= 3).firstOrNull;
    return winner == null
        ? null
        : [
            [winner.key],
          ];
  }
}

void main() {
  test('the registry finds an engine by kind', () {
    final engines = GameEngines([_CountTo3()]);
    expect(engines[GameKind.doubleSix], isA<_CountTo3>());
    expect(engines[GameKind.carrom], isNull);
  });

  test('an engine plays to an outcome', () {
    final game = _CountTo3();
    var s = game.initial(['a', 'b']);
    for (var i = 0; i < 3; i++) {
      s = game.apply(s, 'a');
    }
    expect(game.outcome(s), [
      ['a'],
    ]);
  });
}
