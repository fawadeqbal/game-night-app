import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
    await loadAllLookArt();
  });

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    fakes.online.everyone.value = const Online({});
  });

  Future<TestApp> open(
    WidgetTester tester, {
    String location = '/new/double_six',
    Look look = Look.base,
    Locale locale = const Locale('en'),
  }) async {
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    await app.open(location);
    return app;
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('looks like the web', () {
    for (final look in Look.values) {
      testWidgets('choosing a game (${look.name})', (tester) async {
        await open(tester, location: '/play', look: look);
        await look.checkOwn('choose-game');
      });

      testWidgets('a new room (${look.name})', (tester) async {
        await open(tester, look: look);
        await look.check(tester, 'room/new-room', within: .3);
      });

      // The small web shots were scrolled down.
      for (final game in [
        if (look != Look.small) ...[
          GameKind.snakes,
          GameKind.carrom,
          GameKind.kat,
        ],
      ]) {
        testWidgets('${game.id} for coins (${look.name})', (tester) async {
          await open(tester, location: '/new/${game.id}', look: look);
          await tap(tester, 'Coin table');
          await tap(tester, 'CHOOSE THIS TABLE');
          await look.check(tester, 'room/new-room-${game.id}', within: .3);
        });
      }

      testWidgets('choosing a table (${look.name})', (tester) async {
        await open(tester, look: look);
        await tap(tester, 'Coin table');
        await look.checkOwn('choose-table');
      });

      testWidgets('rules (${look.name})', (tester) async {
        await open(tester, look: look);
        await tap(tester, 'Customize');
        await look.check(tester, 'room/rules-sheet', within: .3);
      });
    }
  });

  testWidgets('from choosing a game to the room', (tester) async {
    final app = await open(tester, location: '/play');
    await tester.drag(find.byType(SwipePager), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Snakes and ladders · Set up your room'), findsOneWidget);
    await tap(tester, 'NEXT');
    expect(app.path.last, '/new/snakes');

    await tester.enterText(find.byType(TextField), 'Friday night');
    await tap(tester, 'CREATE ROOM');
    expect(fakes.rooms.asked, ['create Friday night', 'public true']);
    expect(fakes.rooms.made, RuleChoices.startOf(GameKind.snakes));
    expect(app.path, ['/', '/play', '/room/ABC234']);
  });

  testWidgets('for friends only, without coins', (tester) async {
    await open(tester);
    await tap(tester, 'Invite only');
    await tap(tester, 'CREATE ROOM');
    expect(fakes.rooms.asked, ["create Ali's room"]);
  });

  testWidgets('for coins, at the table you pick', (tester) async {
    await open(tester);
    await tap(tester, 'Coin table');
    // The biggest one there are coins for.
    expect(find.text('Skyline Terrace'), findsOneWidget);
    await tester.drag(find.byType(SwipePager), const Offset(300, 0));
    await tester.pumpAndSettle();
    await tap(tester, 'CHOOSE THIS TABLE');
    expect(find.text('Velvet Room'), findsOneWidget);
    await tap(tester, 'CREATE ROOM');
    expect(fakes.rooms.asked, [
      "create Ali's room",
      'stake 1000',
      'public true',
    ]);
  });

  testWidgets('a table that costs too much says so', (tester) async {
    await open(tester);
    await tap(tester, 'Coin table');
    await tester.drag(find.byType(SwipePager), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tap(tester, 'LOCKED');
    expect(find.textContaining('You need 25,000 coins for'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
  });

  testWidgets('a guest saves first to play for coins', (tester) async {
    fakes = FakeServices(account: guest);
    final app = await open(tester);
    await tap(tester, 'Coin table');
    expect(app.path.last, '/save');
  });

  testWidgets('rules change only when they are saved', (tester) async {
    await open(tester);
    await tap(tester, 'Customize');
    await tap(tester, '1 die');
    await tap(tester, '10');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('5 rolls each'), findsOneWidget);

    await tap(tester, 'Customize');
    await tap(tester, '1 die');
    await tap(tester, '10');
    await tap(tester, 'Save rules');
    expect(find.textContaining('1 die · 10 rolls each'), findsOneWidget);
    await tap(tester, 'CREATE ROOM');
    expect(
      fakes.rooms.made,
      const GameRules.doubleSix(dice: 1, results: 10, rerolls: 1),
    );
  });

  testWidgets('a room that is not made leaves the form as it was', (
    tester,
  ) async {
    fakes.rooms.failure = const NetworkFailure();
    final app = await open(tester);
    await tap(tester, 'CREATE ROOM');
    expect(app.path.last, '/new/double_six');
    expect(find.byType(Notice), findsOneWidget);
  });

  testWidgets('a room that could not be opened to all is still there', (
    tester,
  ) async {
    fakes.rooms.choiceFailure = const NetworkFailure();
    final app = await open(tester);
    await tap(tester, 'CREATE ROOM');
    expect(app.path.last, '/room/ABC234');
    expect(find.textContaining('Room made invite-only'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
  });

  testWidgets('a game that is switched off asks for another', (tester) async {
    await open(tester, location: '/new/chess');
    expect(find.byType(SwipePager), findsOneWidget);
  });

  for (final locale in const [Locale('en'), Locale('ur')]) {
    for (final location in ['/play', '/new/kat']) {
      testWidgets('$location fits with large text (${locale.languageCode})', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await open(
          tester,
          location: location,
          look: Look.small,
          locale: locale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
