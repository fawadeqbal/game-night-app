import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

void main() {
  test('every game keeps its rules through the stored form', () {
    const changed = [
      GameRules.doubleSix(dice: 1, results: 20, timer: 0, rerolls: 3),
      GameRules.snakes(
        exact: false,
        sixRollsAgain: false,
        level: SnakesLevel.easy,
        timer: 30,
      ),
      GameRules.kat(
        pieces: 3,
        fly: false,
        take: KatTake.strict,
        doubleTake: true,
        quietLimit: 0,
        timer: 60,
      ),
      GameRules.carrom(players: 4, target: 29, timer: 10),
      GameRules.ludo(teams: true, pieces: 2, timer: 30),
      GameRules.ticTacToe(timer: 0),
      GameRules.archery(isFar: true, rounds: 6, timer: 0),
      GameRules.rung(isDouble: true, target: 10, timer: 0),
      GameRules.callBreak(hands: 3, timer: 30),
      GameRules.bluff(timer: 15),
    ];
    for (final rules in [...GameKind.values.map(GameRules.of), ...changed]) {
      expect(GameRules.fromMap(rules.game, rules.toMap()), rules);
    }
  });

  test('missing and unknown values take the defaults', () {
    for (final game in GameKind.values) {
      expect(GameRules.fromMap(game, const {}), GameRules.of(game));
    }
    expect(
      GameRules.fromMap(GameKind.snakes, const {'level': 'impossible'}),
      const GameRules.snakes(),
    );
  });

  test('only 4-player Carrom and Ludo for teams have teams', () {
    Room room(GameRules rules) => Room(
      id: 'r',
      code: 'ABC123',
      game: rules.game,
      name: 'Room',
      hostId: 'h',
      rules: rules,
      status: RoomStatus.lobby,
      kind: RoomKind.casual,
      round: 1,
      maxPlayers: 4,
      updatedAt: DateTime.utc(2026),
    );
    expect(room(const GameRules.carrom(players: 4)).hasTeams, isTrue);
    expect(room(const GameRules.carrom()).hasTeams, isFalse);
    expect(room(const GameRules.doubleSix()).hasTeams, isFalse);
    expect(room(const GameRules.ludo(teams: true)).hasTeams, isTrue);
    expect(room(const GameRules.ludo()).hasTeams, isFalse);
  });

  test('without a server there is no timer and nothing to buy', () {
    expect(
      const GameRules.doubleSix(results: 3, rerolls: 1).offline,
      const GameRules.doubleSix(results: 3, timer: 0),
    );
    for (final game in GameKind.values) {
      expect(RuleChoices.startOf(game).offline.timer, 0);
    }
  });
}
