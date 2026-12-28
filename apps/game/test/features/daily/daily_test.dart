import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/daily/daily_notes.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

final _setting = DailyNotebook.settingOf(ali.id);
const _today = '2026-12-22';
const _miss = CarromShot(x: 500, y: 860, vx: 0, vy: -900);

void main() {
  setUpAll(() async {
    await loadAllLookArt();
    await loadFonts();
    await BoardGrain.carrom.load();
  });

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    fakes.dailyShot.kept.value = sampleDaily();
    fakes.dailyShot.keptBoard.value = sampleDailyBoard;
  });

  Future<TestApp> open(
    WidgetTester tester,
    String location, {
    Look look = Look.base,
    Locale locale = const Locale('en'),
  }) async {
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    await app.open(location);
    return app;
  }

  /// Until the board can be played on, or the try is over.
  Future<void> watch(WidgetTester tester) async {
    CarromBoardView view() => tester.widget(find.byType(CarromBoardView));
    await tester.pump();
    for (var at = 0; at < 400 && view().showing != null; at++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(view().showing, isNull);
    await tester.pump(const Duration(seconds: 1));
  }

  /// Lines the shot up with a finger, as a player does.
  Future<void> shoot(WidgetTester tester, CarromShot shot) async {
    final board = tester.getRect(find.byType(CarromBoardView));
    Offset at(double x, double y) =>
        board.topLeft + Offset(x + 58, y + 58) * (board.width / 1116);
    await tester.tapAt(at(shot.x, shot.y));
    await tester.pump();
    const far = 300;
    await tester.tapAt(
      at(
        shot.x + shot.vx / shot.speed * far,
        shot.y + shot.vy / shot.speed * far,
      ),
    );
    await tester.pump();
    tester.widget<CarromPowerBar>(find.byType(CarromPowerBar)).onRelease!(
      shot.speed / CarromShot.fastest,
    );
    await tester.pump();
    await watch(tester);
  }

  /// To the end of the page, clear of the button at the bottom.
  Future<void> scroll(WidgetTester tester) async {
    await tester.drag(find.byType(DailyCard), const Offset(0, -3000));
    await tester.pumpAndSettle();
  }

  /// Uses up a whole try.
  Future<void> fail(WidgetTester tester) async {
    for (var shot = 0; shot < 3; shot++) {
      await shoot(tester, _miss);
    }
    await tester.pumpAndSettle();
  }

  List<CarromPiece> pieces(WidgetTester tester) =>
      tester.widget<CarromBoardView>(find.byType(CarromBoardView)).pieces;

  group('looks', () {
    for (final look in Look.values) {
      testWidgets('home (${look.name})', (tester) async {
        await open(tester, '/', look: look);
        await look.checkOwn('home');
      });

      testWidgets('the page (${look.name})', (tester) async {
        await open(tester, '/shot', look: look);
        await look.checkOwn('page');
      });

      testWidgets('solved (${look.name})', (tester) async {
        fakes.dailyShot.kept.value = sampleDaily(
          tries: const [(shots: 3, stars: 0), (shots: 2, stars: 2)],
          best: const DailyBest(shots: 2, attempt: 2, stars: 2),
          streak: 3,
        );
        await open(tester, '/shot', look: look);
        await look.checkOwn('solved');
      });

      testWidgets('a try (${look.name})', (tester) async {
        await open(tester, '/shot/play', look: look);
        await look.checkOwn('play');
      });
    }

    for (final look in [Look.base, Look.small]) {
      testWidgets('the rest of it (${look.name})', (tester) async {
        final app = await open(tester, '/shot', look: look);
        await tester.drag(find.byType(DailyCard), const Offset(0, -500));
        await tester.pumpAndSettle();
        await look.checkOwn('board');
        await app.open('/shot/answer');
        await look.checkOwn('answer');
      });

      testWidgets('after a try (${look.name})', (tester) async {
        await open(tester, '/shot/play', look: look);
        await shoot(tester, sampleDailyAnswer);
        await tester.pump(const Duration(seconds: 3));
        await look.checkOwn('perfect');
      });

      testWidgets('from a link (${look.name})', (tester) async {
        fakes = FakeServices();
        look.wear(tester, fakes);
        final app = await pumpApp(tester, fakes);
        await app.link('/shot');
        await look.checkOwn('welcome');
      });
    }

    testWidgets('all tries used', (tester) async {
      fakes.dailyShot.kept.value = sampleDaily(
        tries: const [
          (shots: 3, stars: 0),
          (shots: 3, stars: 0),
          (shots: 3, stars: 0),
        ],
      );
      await open(tester, '/shot');
      expect(find.byType(DockButton), findsNothing);
      await Look.base.checkOwn('missed');
    });

    for (final location in ['/shot', '/shot/play']) {
      testWidgets('$location in Urdu', (tester) async {
        await open(tester, location, locale: const Locale('ur'));
        expect(tester.takeException(), isNull);
        await Look.base.checkOwn(
          location.endsWith('play') ? 'urdu_play' : 'urdu_page',
        );
      });
    }

    for (final language in ['en', 'ur']) {
      testWidgets('the smallest phone with larger text ($language)', (
        tester,
      ) async {
        usePhone(tester, const Size(320, 568));
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final app = await pumpApp(tester, fakes, locale: Locale(language));
        // An overflow fails the test.
        for (final location in ['/shot', '/shot/play', '/shot/answer']) {
          await app.open(location);
        }
      });
    }
  });

  testWidgets('one shot, first try: the coins, the stars and nothing left', (
    tester,
  ) async {
    final app = await open(tester, '/');
    await tester.tap(find.byType(ShotCard));
    await tester.pumpAndSettle();
    expect(app.path.last, '/shot');
    await tester.tap(find.byType(DockButton));
    await tester.pumpAndSettle();
    expect(app.path.last, '/shot/play');
    expect(find.text('Try 1 of 3'), findsOneWidget);
    await shoot(tester, sampleDailyAnswer);
    expect(find.text('Perfect!'), findsOneWidget);
    expect(find.text('Daily Shot solved!'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(fakes.dailyShot.saved, [(_today, 1)]);
    // Better than one shot isn't possible.
    expect(find.text('Try again'), findsNothing);
    await tester.tap(find.text('See the board'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/shot');
    expect(find.text('Solved in 1 shot, on try 1'), findsOneWidget);
    expect(find.text('3 days in a row'), findsOneWidget);
    expect(find.byType(DockButton), findsNothing);
    await app.back();
    expect(find.text('In 1 shot'), findsOneWidget);
  });

  testWidgets('three tries, and the best one counts', (tester) async {
    await open(tester, '/shot/play');
    await fail(tester);
    expect(find.text('Out of shots'), findsOneWidget);
    expect(find.text('You have 2 more tries'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Try 2 of 3'), findsOneWidget);
    expect(pieces(tester), hasLength(3));

    await shoot(tester, _miss);
    await shoot(tester, sampleDailyAnswer);
    expect(find.text('Solved!'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Try 3 of 3'), findsOneWidget);
    expect(find.text('Best: 2 shots'), findsOneWidget);

    await fail(tester);
    expect(
      find.text('That was your last try. The answer is here tomorrow'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsNothing);
    expect(fakes.dailyShot.saved, [(_today, 3), (_today, 2), (_today, 3)]);
    expect(fakes.dailyShot.kept.value!.best!.shots, 2);
    await tester.tap(find.text('See the board'));
    await tester.pumpAndSettle();
    expect(find.text('Solved in 2 shots, on try 2'), findsOneWidget);
    expect(find.byType(DockButton), findsNothing);
  });

  testWidgets('starting over asks first, because the try counts', (
    tester,
  ) async {
    await open(tester, '/shot/play');
    expect(find.bySemanticsLabel('Start over'), findsNothing);
    await shoot(tester, _miss);
    await tester.tap(find.bySemanticsLabel('Start over'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep playing'));
    await tester.pumpAndSettle();
    expect(find.text('Try 1 of 3'), findsOneWidget);
    expect(fakes.dailyShot.saved, isEmpty);

    await tester.tap(find.bySemanticsLabel('Start over'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start over').last);
    await tester.pumpAndSettle();
    expect(find.text('Try 2 of 3'), findsOneWidget);
    expect(fakes.dailyShot.saved, [(_today, 1)]);
  });

  testWidgets('a closed app goes on in the same try', (tester) async {
    final app = await open(tester, '/shot');
    await app.open('/shot/play');
    await shoot(tester, _miss);
    await shoot(tester, _miss);
    await app.back();
    expect(find.text('GO ON WITH YOUR TRY'), findsOneWidget);
    await tester.tap(find.byType(DockButton));
    await tester.pumpAndSettle();
    expect(find.text('Try 1 of 3'), findsOneWidget);
    expect(find.text('1'), findsOneWidget, reason: 'one shot left');
    await shoot(tester, _miss);
    await tester.pumpAndSettle();
    expect(fakes.dailyShot.saved, [(_today, 3)]);
  });

  testWidgets('without a connection a try waits on the phone', (tester) async {
    fakes.connectivity.online.value = false;
    final app = await open(tester, '/shot');
    await app.open('/shot/play');
    await shoot(tester, sampleDailyAnswer);
    expect(find.text('Perfect!'), findsOneWidget);
    expect(fakes.dailyShot.saved, isEmpty);
    await app.back();
    expect(find.text('Solved in 1 shot, on try 1'), findsOneWidget);
    expect(find.textContaining('as soon as you are back'), findsOneWidget);

    fakes.connectivity.online.value = true;
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(fakes.dailyShot.saved, [(_today, 1)]);
    expect(find.text('Daily Shot solved!'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Solved in 1 shot, on try 1'), findsOneWidget);
    expect(fakes.settings.values[_setting], contains('"done":{}'));
  });

  testWidgets('a try the server refuses is let go', (tester) async {
    fakes.dailyShot.failure = const RuleFailure('That day is over');
    await open(tester, '/shot/play');
    await fail(tester);
    expect(fakes.settings.values[_setting], contains('"done":{}'));
  });

  testWidgets('seven days in a row bring the bonus', (tester) async {
    fakes.dailyShot.kept.value = sampleDaily(streak: 6);
    await open(tester, '/shot/play');
    await shoot(tester, sampleDailyAnswer);
    expect(find.text('Seven days in a row!'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.text('See the board'));
    await tester.pumpAndSettle();
    expect(find.text('A whole week! You got 50 extra coins'), findsOneWidget);
  });

  testWidgets('the message to friends tells the stars, not the answer', (
    tester,
  ) async {
    fakes.dailyShot.kept.value = sampleDaily(
      tries: const [(shots: 2, stars: 2)],
      best: const DailyBest(shots: 2, attempt: 1, stars: 2),
    );
    await open(tester, '/shot');
    await tester.ensureVisible(find.text('WhatsApp'));
    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    expect(
      fakes.sharing.done.single,
      endsWith(
        'Game Night · Daily Shot #12\n'
        '⭐⭐ Solved in 2 shots, on try 1\n'
        'Can you beat me? https://gamenight.fawadiqbal.dev/#/shot',
      ),
    );
  });

  testWidgets('a friend without an account plays from the link', (
    tester,
  ) async {
    fakes = FakeServices();
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.link('https://gamenight.fawadiqbal.dev/#/shot');
    fakes.dailyShot.kept.value = sampleDaily(streak: 0);
    await tester.tap(find.text('Play now'));
    await tester.pumpAndSettle();
    expect(fakes.auth.calls, ['guest']);
    expect(app.path.last, '/shot');
    await tester.tap(find.byType(DockButton));
    await tester.pumpAndSettle();
    await shoot(tester, sampleDailyAnswer);
    await tester.pumpAndSettle();
    expect(fakes.dailyShot.saved, [(_today, 1)]);
  });

  testWidgets('and one with an account signs in, then comes back to it', (
    tester,
  ) async {
    fakes = FakeServices();
    fakes.dailyShot.kept.value = sampleDaily();
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.link('/shot');
    await tester.tap(find.text('I have an account'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/login');
    fakes.auth.account.value = ali;
    await tester.pumpAndSettle();
    expect(app.path.last, '/shot');
    expect(find.byType(DockButton), findsOneWidget);
  });

  group('home', () {
    testWidgets('has no card on a day without a shot', (tester) async {
      fakes.dailyShot.kept.value = const DailyShots();
      await open(tester, '/');
      expect(find.byType(ShotCard), findsNothing);
    });

    testWidgets('has no card while the team has it switched off', (
      tester,
    ) async {
      fakes.config.kept.value = const AppConfig(off: {'daily_shot'});
      await open(tester, '/');
      expect(find.byType(ShotCard), findsNothing);
    });

    testWidgets('has none from yesterday', (tester) async {
      fakes.dailyShot.kept.value = DailyShots(
        today: sampleDaily().today,
        ends: DateTime(2026, 12, 22, 11),
      );
      await open(tester, '/');
      expect(find.byType(ShotCard), findsNothing);
    });
  });

  testWidgets('the reminder can be switched off', (tester) async {
    await open(tester, '/shot');
    await scroll(tester);
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    expect(fakes.dailyShot.reminders, [false]);
  });

  testWidgets('the answer of the day before is shown, and nothing counts', (
    tester,
  ) async {
    await open(tester, '/shot');
    await scroll(tester);
    await tester.tap(find.byType(NavCard));
    await tester.pumpAndSettle();
    final before = pieces(tester);
    await tester.tap(find.text('Show me'));
    await watch(tester);
    expect(pieces(tester), before, reason: 'the board is as it was');
    await shoot(tester, _miss);
    await tester.pumpAndSettle();
    expect(fakes.dailyShot.saved, isEmpty);
    expect(fakes.settings.values[_setting], isNull);
  });

  testWidgets('a guest is asked to save, to be seen on the board', (
    tester,
  ) async {
    fakes.auth.account.value = guest;
    fakes.dailyShot.keptBoard.value = const DailyBoard(players: 1);
    final app = await open(tester, '/shot');
    final save = find.text('Your account');
    await scroll(tester);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(app.path.last, '/save');
  });
}
