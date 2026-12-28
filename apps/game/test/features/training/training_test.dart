import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/training/training_progress.dart';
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

final _first = CarromLessons.all.first;
final _setting = TrainingSolutions.settingOf(ali.id);

/// Six solved, 14 stars.
const _halfway = Training(
  stars: {
    'carrom-1-01': 3,
    'carrom-1-02': 3,
    'carrom-1-03': 2,
    'carrom-1-04': 1,
    'carrom-1-05': 3,
    'carrom-1-06': 2,
  },
  prizes: [100, 200, 300],
);

Training _allBut(int left, {Map<int, int> paid = const {}}) => Training(
  stars: {
    for (final lesson in CarromLessons.all)
      if (lesson.place != left) lesson.id: 3,
  },
  paid: paid,
  prizes: const [100, 200, 300],
);

/// Everything but the stage of [lesson], so that it is open.
Training _upTo(CarromLesson lesson) => Training(
  stars: {
    for (final other in CarromLessons.all)
      if (other.stage != lesson.stage) other.id: 3,
  },
  prizes: const [100, 200, 300],
);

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
  });

  void counted(Training training) {
    fakes.training.kept
      ..value = training
      ..answer = Ok(training);
  }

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

  String? line(WidgetTester tester) =>
      tester.widget<StatusPill>(find.byType(StatusPill)).text;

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

  /// Lines the shot up with a finger, as a player does: first the striker,
  /// then the aim, then the power.
  Future<void> shoot(WidgetTester tester, CarromShot shot) async {
    final board = tester.getRect(find.byType(CarromBoardView));
    Offset at(double x, double y) =>
        board.topLeft + Offset(x + 58, y + 58) * (board.width / 1116);
    await tester.tapAt(at(shot.x, shot.y));
    await tester.pump();
    const far = 600;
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
  }

  /// Goes nowhere near a piece.
  Future<void> miss(WidgetTester tester) async {
    await shoot(tester, const CarromShot(x: 500, y: 860, vx: 0, vy: -900));
    await watch(tester);
  }

  group('looks', () {
    for (final look in Look.values) {
      testWidgets('the training (${look.name})', (tester) async {
        counted(_halfway);
        await open(tester, '/training', look: look);
        await look.checkOwn('training');
      });

      testWidgets('the queen (${look.name})', (tester) async {
        final lesson = CarromLessons.byId('carrom-3-10')!;
        counted(_upTo(lesson));
        await open(tester, '/training/${lesson.id}', look: look);
        await look.checkOwn('queen');
      });

      testWidgets('a challenge (${look.name})', (tester) async {
        await open(tester, '/training/carrom-1-08', look: look);
        await look.checkOwn('lesson');
      });

      testWidgets('solved (${look.name})', (tester) async {
        await open(tester, '/training/${_first.id}', look: look);
        await shoot(tester, _first.answer.single);
        await watch(tester);
        await look.checkOwn('solved');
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
        for (final lesson in CarromLessons.all) {
          counted(_upTo(lesson));
          await tester.pumpAndSettle();
          await app.open('/training/${lesson.id}');
        }
      });
    }

    for (final look in [Look.base, Look.small]) {
      testWidgets('the ways in (${look.name})', (tester) async {
        fakes.config.kept.value = const AppConfig();
        final app = await open(tester, '/quick/carrom', look: look);
        await look.checkOwn('quick');
        await app.open('/cpu/carrom');
        await look.checkOwn('setup');
        await tester.tap(find.byType(DockButton));
        await tester.pumpAndSettle();
        await look.checkOwn('offer');
      });

      testWidgets('being shown (${look.name})', (tester) async {
        await open(tester, '/training/${_first.id}', look: look);
        for (var shot = 0; shot < _first.mostShots; shot++) {
          await miss(tester);
        }
        await look.checkOwn('out');
        await tester.tap(find.text('Show me').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1200));
        await look.checkOwn('shown');
        await watch(tester);
      });
    }

    for (final location in ['/training', '/training/carrom-1-05']) {
      testWidgets('$location in Urdu', (tester) async {
        counted(_halfway);
        await open(tester, location, locale: const Locale('ur'));
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(ScreenShot),
          matchesGoldenFile(
            'goldens/urdu_${location.contains('-') ? 'lesson' : 'training'}'
            '.png',
          ),
        );
      });
    }
  });

  group('the shots a player lines up solve', () {
    for (final lesson in CarromLessons.all) {
      testWidgets(lesson.id, (tester) async {
        counted(_upTo(lesson));
        await open(tester, '/training/${lesson.id}');
        for (final shot in lesson.answer) {
          await shoot(tester, shot);
          await watch(tester);
        }
        expect(find.text('Perfect!'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(fakes.training.saved, [(lesson.id, lesson.par)]);
      });
    }
  });

  testWidgets('a stage opens with 20 stars of the one before', (tester) async {
    Training stars(int others) => Training(
      stars: {
        for (final lesson in CarromLessons.of(1))
          lesson.id: lesson.place > 9 ? 1 : others,
      },
      prizes: const [100, 200, 300],
    );
    counted(stars(2));
    final app = await open(tester, '/training');
    expect(find.text('19/30'), findsOneWidget);
    expect(find.text('Get 1 more star in Beginner to open it'), findsOneWidget);
    expect(
      find.text('Get 20 more stars in Intermediate to open it'),
      findsOneWidget,
    );
    // Its address doesn't open it either.
    await app.open('/training/carrom-2-01');
    expect(find.byType(CarromBoardView), findsNothing);

    counted(stars(3));
    await tester.pumpAndSettle();
    expect(find.byType(CarromBoardView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the line of the shot gets shorter with each stage', (
    tester,
  ) async {
    counted(_upTo(CarromLessons.of(3).first));
    final app = await open(tester, '/training/carrom-1-01');
    double? reach() => tester
        .widget<CarromBoardView>(find.byType(CarromBoardView))
        .aimReach;
    expect(reach(), isNull);
    await app.open('/training/carrom-2-01');
    final some = reach()!;
    await app.open('/training/carrom-3-01');
    expect(reach(), lessThan(some));
  });

  testWidgets('the queen has to be covered', (tester) async {
    final lesson = CarromLessons.byId('carrom-3-04')!;
    final [queen, cover] = lesson.answer;
    counted(_upTo(lesson));
    await open(tester, '/training/${lesson.id}');
    await shoot(tester, cover);
    await watch(tester);
    expect(line(tester), startsWith('The queen goes in before the last'));
    await shoot(tester, queen);
    await watch(tester);
    expect(line(tester), startsWith('*Cover the queen*'));
    expect(find.text('Queen: cover her'), findsOneWidget);
    await miss(tester);
    expect(line(tester), 'No cover: the queen goes back to the middle');
    await tester.pumpAndSettle();
  });

  testWidgets('one more shot is one star less, and the board plays on', (
    tester,
  ) async {
    final app = await open(tester, '/training');
    await tester.tap(find.byType(DockButton));
    await tester.pumpAndSettle();
    expect(app.path.last, '/training/${_first.id}');
    await miss(tester);
    expect(line(tester), 'Missed. Play on from here');
    await shoot(tester, _first.answer.single);
    await watch(tester);
    expect(find.text('Solved!'), findsOneWidget);
    expect(tester.widget<StarRow>(find.byType(StarRow)).stars, 2);
    await tester.tap(find.text('Next challenge'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/training/carrom-1-02');
    await app.back();
    expect(app.path.last, '/training');
    expect(find.text('2/30'), findsOneWidget);
  });

  testWidgets('after three misses the right shot can be seen', (tester) async {
    await open(tester, '/training/${_first.id}');
    expect(find.text('Show me'), findsNothing);
    for (var shot = 0; shot < _first.mostShots; shot++) {
      await miss(tester);
    }
    expect(find.text('Out of shots'), findsOneWidget);
    expect(fakes.training.saved, isEmpty);
    await tester.tap(find.text('Show me').last);
    await tester.pump();
    expect(line(tester), '*Watch* how it is done');
    await watch(tester);
    // Then it is up to the player, and nothing was solved for them.
    expect(line(tester), 'Stuck? Tap *Show me*, then do the same');
    expect(fakes.settings.values[_setting], isNull);
    await shoot(tester, _first.answer.single);
    await watch(tester);
    expect(find.text('Perfect!'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('a black piece in a pocket sets the board up again', (
    tester,
  ) async {
    await open(tester, '/training/carrom-1-08');
    final before = tester
        .widget<CarromBoardView>(find.byType(CarromBoardView))
        .pieces;
    // Straight at the black one, in line with the pocket.
    await shoot(
      tester,
      const CarromShot(x: 500, y: 860, vx: -433.95, vy: -1225.43),
    );
    await watch(tester);
    final after = tester
        .widget<CarromBoardView>(find.byType(CarromBoardView))
        .pieces;
    expect(line(tester), 'A black one went in. The board is set up again');
    expect(after, before);
  });

  testWidgets('the last one of a stage brings its prize', (tester) async {
    counted(_allBut(1));
    fakes.training.won = 100;
    await open(tester, '/training/${_first.id}');
    await shoot(tester, _first.answer.single);
    await watch(tester);
    expect(find.text('Beginner stage complete!'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('without a connection the stars wait on the phone', (
    tester,
  ) async {
    counted(_allBut(1));
    fakes.training.won = 100;
    fakes.connectivity.online.value = false;
    final app = await open(tester, '/training');
    await app.open('/training/${_first.id}');
    await shoot(tester, _first.answer.single);
    await watch(tester);
    expect(find.text('Perfect!'), findsOneWidget);
    expect(fakes.training.saved, isEmpty);
    await app.back();
    expect(find.text('30/30'), findsOneWidget);
    expect(find.textContaining('as soon as you are back'), findsOneWidget);

    fakes.connectivity.online.value = true;
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(fakes.training.saved, [(_first.id, 1)]);
    expect(find.text('Beginner stage complete!'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('what a closed app had not sent goes out at the next start', (
    tester,
  ) async {
    fakes.settings.values[_setting] =
        '{"${_first.id}":[{"x":272,"y":860,"vx":-360.51,"vy":-1249.01}]}';
    await open(tester, '/');
    expect(fakes.training.saved, [(_first.id, 1)]);
  });

  testWidgets('shots the server refuses are not sent again', (tester) async {
    fakes.settings.values[_setting] =
        '{"${_first.id}":[{"x":272,"y":860,"vx":0,"vy":-1249.01}]}';
    fakes.training.failure = const RuleFailure('no');
    await open(tester, '/training');
    expect(fakes.settings.values[_setting], '{}');
    expect(find.text('0/30'), findsOneWidget);
  });

  testWidgets('a prize that was paid says so', (tester) async {
    counted(_allBut(0, paid: {1: 80}));
    await open(tester, '/training');
    expect(
      find.textContaining('Stage prize collected', findRichText: true),
      findsOneWidget,
    );
    expect(find.byType(DockButton), findsNothing);
  });

  group('before the first game', () {
    testWidgets('a new player is offered the first challenge once', (
      tester,
    ) async {
      final app = await open(tester, '/cpu/carrom');
      await tester.tap(find.byType(DockButton));
      await tester.pumpAndSettle();
      expect(find.text('New to Carrom?'), findsOneWidget);
      await tester.tap(find.text('Learn the first shot'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/training/${_first.id}');

      await app.back();
      await tester.tap(find.byType(DockButton));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('New to Carrom?'), findsNothing);
      expect(find.byType(CarromBoardView), findsOneWidget);
    });

    testWidgets('and can start the game all the same', (tester) async {
      await open(tester, '/cpu/carrom');
      await tester.tap(find.byType(DockButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start the game'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CarromBoardView), findsOneWidget);
    });

    testWidgets('someone who has trained is not asked', (tester) async {
      counted(_halfway);
      await open(tester, '/cpu/carrom');
      expect(find.text('Beginner · 14 of 30 stars'), findsOneWidget);
      await tester.tap(find.byType(DockButton));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('New to Carrom?'), findsNothing);
    });
  });
}
