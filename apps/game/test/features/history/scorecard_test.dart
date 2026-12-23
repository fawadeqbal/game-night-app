import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/history_samples.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/saved_games.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() => fakes = FakeServices(account: ali));

  Future<TestApp> start(WidgetTester tester, GameRecord? record) async {
    fakes.history.record = record;
    final app = await pumpApp(tester, fakes);
    await app.open('/game/a-game');
    return app;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The numbers of the player who is shown.
  Map<String, String> stats(WidgetTester tester) => {
    for (final Stat(:label, :value)
        in tester.widget<StatGrid>(find.byType(StatGrid)).stats)
      label: value,
  };

  testWidgets('double six: every roll side by side', (tester) async {
    await start(tester, webGame(GameKind.doubleSix));
    expect(find.text('Defeat'), findsOne);
    expect(find.text('Roll by roll'), findsOne);
    expect(stats(tester), {
      'Best roll': '9',
      'Average': '7.7',
      'Chains': '0',
      'Double sixes': '0',
      'Cancelled': '0',
      'Dice throws': '3',
    });
    await tap(
      tester,
      find.descendant(
        of: find.byType(PlayerTabs<String>),
        matching: find.text('Sara'),
      ),
    );
    expect(stats(tester)['Best roll'], '11');
  });

  testWidgets('double six: a chain, three sixes and a super over', (
    tester,
  ) async {
    Map<String, Object?> roll(
      List<List<int>> throws,
      int value, {
      bool isCancelled = false,
      int superOver = 0,
    }) => {
      'rolls': throws,
      'value': value,
      if (isCancelled) 'cancelled': true,
      if (superOver > 0) 'so': superOver,
    };
    final game = webGame(GameKind.doubleSix);
    await start(
      tester,
      game.copyWith(
        players: [
          game.players.first.copyWith(
            results: [
              roll([
                [6, 6],
                [2, 3],
              ], 17),
              roll(
                [
                  [6, 6],
                  [6, 6],
                  [6, 6],
                ],
                0,
                isCancelled: true,
              ),
              roll(
                [
                  [4, 4],
                ],
                8,
                superOver: 1,
              ),
            ],
          ),
          game.players.last,
        ],
      ),
    );
    expect(find.text('Six chain'), findsOne);
    expect(find.text('Super over'), findsWidgets);
  });

  testWidgets('snakes: the climbs and the falls', (tester) async {
    await start(tester, webGame(GameKind.snakes));
    expect(find.text('Victory!'), findsOne);
    expect(stats(tester), {
      'Rolls': '13',
      'Ladders': '1',
      'Snakes': '0',
      'Sixes': '1',
      'Best climb': '57',
      'Worst fall': '0',
    });
    expect(find.text('Climbed 57'), findsOne);
  });

  testWidgets('kat: points as players write them', (tester) async {
    await start(tester, webGame(GameKind.kat));
    expect(stats(tester), {'Moves': '16', 'Kats': '4', 'Taken': '4'});
    expect(find.text('Took e3'), findsOne);
  });

  testWidgets('carrom: pieces, fouls and boards', (tester) async {
    await start(tester, webGame(GameKind.carrom));
    expect(stats(tester)['Shots'], '91');
    expect(stats(tester)['Fouls'], '3');
    expect(find.text('Foul: striker pocketed'), findsWidgets);
    expect(find.text('Won board 1'), findsOne);
  });

  testWidgets('leads to the replay', (tester) async {
    Look.base.wear(tester, fakes);
    final app = await start(tester, webGame(GameKind.kat));
    await tester.tap(find.text('Watch the replay'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(app.path.last, '/replay/a-game');
  });

  testWidgets('a game from before replays keeps what it knows', (tester) async {
    await start(tester, webGame(GameKind.carrom, hasMoves: false));
    expect(find.text('Victory!'), findsOne);
    expect(find.text('Watch the replay'), findsNothing);
    expect(find.byType(PlayerTabs<String>), findsNothing);
  });

  testWidgets('a match leads to its tournament', (tester) async {
    final app = await start(
      tester,
      playedGame('g', mode: RecordMode.tournament).copyWith(
        match: const GameRecordMatch(
          tournamentId: 'c1',
          tournament: 'Eid cup',
          round: 2,
          rounds: 2,
        ),
      ),
    );
    await tester.tap(find.text('Eid cup · Final'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(app.path.last, '/t/c1');
  });

  testWidgets('no such game, and one that could not be fetched', (
    tester,
  ) async {
    final app = await start(tester, null);
    expect(find.text('Scorecard not found'), findsOne);
    fakes.history.failure = const RuleFailure('rule', 'They are busy');
    await app.open('/game/other');
    expect(find.text('Try again'), findsOne);
  });

  for (final locale in const [Locale('en'), Locale('ur')]) {
    for (final game in GameKind.values.where((game) => game.isOnline)) {
      testWidgets('large text on a small phone, ${game.id} $locale', (
        tester,
      ) async {
        Look.small.wear(tester, fakes);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        fakes.history.record = webGame(game);
        final app = await pumpApp(tester, fakes, locale: locale);
        await app.open('/game/a-game');
        expect(tester.takeException(), isNull);
        expect(find.byType(StatGrid), findsOne);
      });
    }
  }
}
