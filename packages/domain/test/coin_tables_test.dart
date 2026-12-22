import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

void main() {
  const config = AppConfig();

  test('a table wears the look it has reached', () {
    expect(config.lookOf(20).name, 'Garden Café');
    expect(config.lookOf(499).name, 'Lantern Lounge');
    expect(config.lookOf(500).name, 'Marble Hall');
    expect(config.lookOf(900000000).name, "Emperor's Throne");
  });

  test('the tiers run from the first look to the last', () {
    expect(config.tierOf(50), 0);
    expect(config.tierOf(5000), 5);
    expect(config.tierOf(50000000), CoinTables.topTier);
  });

  test("the team's own looks take over", () {
    const mine = AppConfig(
      tables: [
        TableLook(
          stake: 10,
          name: 'Only one',
          tagline: '',
          icon: '',
          light: 0,
          dark: 0,
        ),
      ],
    );
    expect(mine.lookOf(5000).name, 'Only one');
    expect(mine.tierOf(5000), 0);
  });

  test('a game is on until the team says otherwise', () {
    final some = AppConfig(
      games: {
        GameKind.kat: GameSettings(
          modes: {PlayMode.cpu},
          tables: const [50],
          freeTable: true,
          quickRules: GameRules.of(GameKind.kat),
          rankedRules: GameRules.of(GameKind.kat),
          tournamentFees: const [],
          freeTournaments: true,
          winnerPercent: 100,
        ),
      },
    );
    expect(some.gamesFor(PlayMode.room), [
      GameKind.doubleSix,
      GameKind.snakes,
      GameKind.carrom,
    ]);
    expect(some.isOn(GameKind.kat, PlayMode.cpu), isTrue);
    expect(some.stakesOf(GameKind.kat), [50]);
    expect(some.stakesOf(GameKind.carrom), hasLength(9));
  });

  test('a small Kat board has no taking or flying', () {
    const rules = KatRules(take: KatTake.always, doubleTake: true, timer: 45);
    final small = rules.withPieces(3);
    expect(small, const KatRules(pieces: 3, fly: false, timer: 45));
    expect(rules.withPieces(6).fly, isFalse);
    expect(small.withPieces(9).fly, isTrue);
  });

  test('every start is one of the choices', () {
    for (final game in GameKind.values) {
      final rules = RuleChoices.startOf(game);
      expect(rules.game, game);
      expect(RuleChoices.timersOf(game), contains(rules.timer));
    }
  });
}
