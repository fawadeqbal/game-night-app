import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/replay/replay_speed.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';
import '../../support/saved_games.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.tiles.load();
    await BoardGrain.carrom.load();
  });

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    for (var at = 0; at < milliseconds; at += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<TestApp> open(
    WidgetTester tester,
    GameRecord? game, {
    String screen = 'replay',
    Look look = Look.base,
    Locale locale = const Locale('en'),
    ReplaySpeed speed = ReplaySpeed.fast,
  }) async {
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    fakes.history.record = game;
    fakes.settings.values['replay_speed'] = speed.name;
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    app.navigation.open('/$screen/a-game');
    // Until the page has slid in.
    await wait(tester, 600);
    return app;
  }

  ReplayBar<ReplaySpeed> bar(WidgetTester tester) =>
      tester.widget(find.byType(ReplayBar<ReplaySpeed>));

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(
      find.byWidgetPredicate((w) => w is ReplayButton && w.label == label),
    );
    await tester.pump();
  }

  /// Watches until move [played] is on the board, stops there and waits for
  /// it to end.
  Future<void> watchTo(WidgetTester tester, int played) async {
    for (var tries = 0; bar(tester).played < played; tries++) {
      expect(tries, lessThan(2000));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tap(tester, 'Pause');
    await wait(tester, 6000);
  }

  Future<void> watchAll(WidgetTester tester, Type end) async {
    for (var tries = 0; find.byType(end).evaluate().isEmpty; tries++) {
      expect(tries, lessThan(4000));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('on every phone', () {
    for (final look in Look.values) {
      for (final (game, name, played, within) in [
        // Dice, edges and cards wear the players' colours, unlike the web's.
        (GameKind.doubleSix, 'double-six', 4, .16),
        (GameKind.snakes, 'snakes', 9, .16),
        (GameKind.kat, 'kat', 10, .16),
        // Its controls stand beside the board, so the board is smaller.
        (GameKind.carrom, 'carrom', 5, .28),
      ]) {
        testWidgets('$name (${look.name})', (tester) async {
          await open(tester, webGame(game), look: look);
          await watchTo(tester, played);
          await look.check(tester, 'replay/$name-paused', within: within);
        });
      }

      testWidgets('to the end (${look.name})', (tester) async {
        await open(tester, webGame(GameKind.doubleSix), look: look);
        await watchAll(tester, ReplayEnd);
        await wait(tester, 2500);
        await look.check(tester, 'replay/over', within: .16);
      });

      testWidgets('a clip (${look.name})', (tester) async {
        await open(
          tester,
          webGame(GameKind.doubleSix),
          screen: 'clip',
          look: look,
        );
        await look.check(tester, 'replay/clip-setup', within: .12);
        await tester.tap(find.text('Start'));
        await wait(tester, 1600);
        await look.check(tester, 'replay/clip-countdown', within: .2);
        await wait(tester, 1500);
        expect(find.byType(CountdownCover), findsNothing);
        await wait(tester, 2600);
        await look.check(tester, 'replay/clip-playing', within: .2);
        await watchAll(tester, ClipDone);
        await wait(tester, 600);
        await look.check(tester, 'replay/clip-done', within: .2);
      });

      testWidgets('nothing to play back (${look.name})', (tester) async {
        await open(
          tester,
          webGame(GameKind.carrom, hasMoves: false),
          look: look,
        );
        await look.check(tester, 'replay/not-available', within: .17);
      });
    }
  });

  testWidgets('carrom on a phone on its side', (tester) async {
    fakes.history.record = webGame(GameKind.carrom);
    usePhone(tester, const Size(740, 360));
    final app = await pumpApp(tester, fakes);
    app.navigation.open('/replay/a-game');
    await wait(tester, 600);
    await watchTo(tester, 2);
    expect(tester.takeException(), isNull);
    final wood = tester.getRect(find.byType(CarromBoardView));
    expect(wood.height, greaterThan(300));
    expect(
      tester.getRect(find.byType(ReplayBar<ReplaySpeed>)).overlaps(wood),
      isFalse,
    );
  });

  testWidgets('goes by itself, stops and starts over', (tester) async {
    await open(tester, webGame(GameKind.kat));
    expect(bar(tester).played, 0);
    await wait(tester, 1000);
    expect(bar(tester).played, 1);

    await watchTo(tester, 3);
    await wait(tester, 5000);
    expect(bar(tester).played, 3);
    expect(bar(tester).isPaused, isTrue);

    await tap(tester, 'Play');
    await wait(tester, 300);
    expect(bar(tester).played, 4);

    await tap(tester, 'From the start');
    expect(bar(tester).played, 0);
    expect(tester.widget<KatBoardView>(find.byType(KatBoardView)).pieces, (
      0,
      0,
    ));
  });

  testWidgets('goes at the speed that was chosen, next time too', (
    tester,
  ) async {
    Future<int> movesIn(WidgetTester tester, int milliseconds) async {
      final before = bar(tester).played;
      await wait(tester, milliseconds);
      return bar(tester).played - before;
    }

    await open(tester, webGame(GameKind.kat), speed: ReplaySpeed.slow);
    await wait(tester, 1500);
    final slow = await movesIn(tester, 9000);
    await tester.tap(find.text('Fast'));
    await wait(tester, 2000);
    expect(await movesIn(tester, 9000), greaterThan(slow * 2));
    expect(fakes.settings.values['replay_speed'], 'fast');
  });

  testWidgets('watches again from the end, or goes on to a clip', (
    tester,
  ) async {
    final app = await open(tester, webGame(GameKind.doubleSix));
    await watchAll(tester, ReplayEnd);
    expect(find.textContaining('Sara wins!', findRichText: true), findsOne);
    await tap(tester, 'Watch again');
    expect(bar(tester).played, 0);

    await watchAll(tester, ReplayEnd);
    await tap(tester, 'Share a clip');
    await wait(tester, 600);
    expect(app.path.last, '/clip/a-game');
  });

  testWidgets('leaves at once', (tester) async {
    final app = await open(tester, webGame(GameKind.snakes));
    await app.back();
    expect(app.path, ['/']);
  });

  testWidgets('says whose turn was skipped, and nothing can be played', (
    tester,
  ) async {
    final game = webGame(GameKind.snakes);
    final moves = [
      game.moves!.first,
      {
        'k': 'skip',
        's': 1,
        'd': {'name': 'Sara'},
      },
      ...game.moves!.skip(2),
    ];
    await open(tester, game.copyWith(moves: moves));
    for (var at = 0; at < 60 && bar(tester).played < 2; at++) {
      await wait(tester, 100);
    }
    await wait(tester, 300);
    expect(find.text("Sara's turn was skipped"), findsOne);
    await tester.tapAt(tester.getCenter(find.byType(MaterialApp)));
    await wait(tester, 1500);
    expect(fakes.moves.asked, isEmpty);
  });

  testWidgets('a clip has nothing to press and calls everyone by name', (
    tester,
  ) async {
    await open(tester, webGame(GameKind.doubleSix), screen: 'clip');
    await tester.tap(find.text('Start'));
    await wait(tester, 3500);
    expect(find.byType(CountdownCover), findsNothing);
    expect(find.byType(ReplayButton), findsNothing);
    expect(find.byType(RoomStripButton), findsNothing);
    expect(find.text('You'), findsNothing);
    expect(find.text('Ali'), findsOne);

    await watchAll(tester, ClipDone);
    await tap(tester, 'Record again');
    await wait(tester, 100);
    expect(find.text('Start'), findsOne);
    // From the first roll once more.
    await tester.tap(find.text('Start'));
    await wait(tester, 100);
    expect(find.byType(CountdownCover), findsOne);
    expect(
      tester.widget<ReplayProgress>(find.byType(ReplayProgress)).played,
      0,
    );
  });

  testWidgets('leaving during the countdown stops it', (tester) async {
    final app = await open(tester, webGame(GameKind.kat), screen: 'clip');
    await tester.tap(find.text('Start'));
    await wait(tester, 1200);
    await app.back();
    await wait(tester, 5000);
    expect(app.path, ['/']);
  });

  testWidgets('without a connection it says so, and tries again', (
    tester,
  ) async {
    fakes.history.failure = const NetworkFailure('');
    await open(tester, webGame(GameKind.kat));
    expect(find.byType(StatePanel), findsOne);
    fakes.history.failure = null;
    await tester.tap(find.text('Try again'));
    await wait(tester, 300);
    expect(find.byType(KatBoardView), findsOne);
  });

  testWidgets('a game nobody knows', (tester) async {
    await open(tester, null);
    expect(find.text('Replay not available'), findsOne);
  });

  testWidgets('in Urdu, with large letters', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(
      tester,
      webGame(GameKind.doubleSix),
      look: Look.small,
      locale: const Locale('ur'),
    );
    await watchAll(tester, ReplayEnd);
    expect(tester.takeException(), isNull);
  });
}
