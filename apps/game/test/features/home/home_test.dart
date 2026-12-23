import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _stage = MatchStage(
  tournament: 'Friday cup',
  format: TournamentFormat.knockout,
  round: 2,
  rounds: 3,
);

const _search = Ongoing.room(
  id: 'r1',
  code: 'ABC234',
  name: 'Carrom',
  status: RoomStatus.lobby,
  kind: RoomKind.quick,
);

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<TestApp> open(WidgetTester tester, [Size? size]) {
    size == null ? usePhone(tester) : usePhone(tester, size);
    return pumpApp(tester, fakes);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('looks like the web', () {
    for (final look in Look.values) {
      for (final (name, progress, activities) in [
        ('new-player', sampleProgress(coins: 0, level: 1), 0),
        (
          'rich-player',
          sampleProgress(coins: 12450, gems: 36, level: 24, intoLevel: 50),
          1,
        ),
      ]) {
        testWidgets('$name (${look.name})', (tester) async {
          fakes.progress.kept.value = progress;
          fakes.notifications.counts.value = WaitingCounts(
            activities: activities,
          );
          fakes.online.everyone.value = const Online({
            'ali': Doing(DoingWhat.menu),
          });
          look.wear(tester, fakes);
          await pumpApp(tester, fakes);
          // The dice lie another way each time they are shot, and the web leaves
          // two pixels more under the dock on some phones. The web was shot
          // without its bell.
          await look.check(tester, 'home/$name', within: .09);
        });
      }
    }
  });

  testWidgets('the dice are the ones the player chose, at once', (
    tester,
  ) async {
    DiceSkin worn() => WornDice.of(tester.element(find.byType(IdleDie).first));
    fakes.progress.kept.value = sampleProgress();
    await open(tester);
    expect(worn(), DiceSkin.classic);
    fakes.progress.kept.value = sampleProgress().copyWith(
      equipped: const {'dice': 'ruby'},
    );
    await tester.pumpAndSettle();
    expect(worn(), DiceSkin.ruby);
  });

  testWidgets('a frame shows at the top and in the menu, at once', (
    tester,
  ) async {
    Set<AvatarFrame> worn() => {
      for (final face in tester.widgetList<GameAvatar>(find.byType(GameAvatar)))
        if (face.name == ali.name) face.frame,
    };
    fakes.progress.kept.value = sampleProgress();
    await open(tester);
    expect(worn(), {AvatarFrame.none});
    fakes.progress.kept.value = sampleProgress().copyWith(
      equipped: const {'frame': 'fire'},
    );
    await tester.pumpAndSettle();
    expect(worn(), {AvatarFrame.fire});
    await tester.tap(find.byType(MenuButton));
    await tester.pumpAndSettle();
    expect(find.byType(MenuPlayer), findsOne);
    expect(worn(), {AvatarFrame.fire});
  });

  group('the bell', () {
    Finder bell() => find.byType(BellButton);

    testWidgets('counts what is unread and opens the inbox', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await open(tester);
      expect(find.bySemanticsLabel('Notifications'), findsOne);
      expect(
        find.descendant(of: bell(), matching: find.byType(CountBadge)),
        findsNothing,
      );
      fakes.notifications.byCategory.value = const {
        NotificationCategory.friends: 2,
        NotificationCategory.news: 1,
      };
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Notifications, 3 unread'), findsOne);
      expect(find.descendant(of: bell(), matching: find.text('3')), findsOne);
      await tester.tap(bell());
      await tester.pumpAndSettle();
      expect(app.path.last, AppScreen.notifications.path);
      handle.dispose();
    });

    for (final (language, width) in [
      ('en', 320.0),
      ('ur', 320.0),
      ('en', 341.0),
      ('ur', 341.0),
      ('en', 360.0),
    ]) {
      testWidgets('fits next to a rich player ($language, $width)', (
        tester,
      ) async {
        fakes.progress.kept.value = sampleProgress(
          coins: 124500000,
          gems: 36900,
          level: 124,
        );
        fakes.notifications.byCategory.value = const {
          NotificationCategory.news: 120,
        };
        usePhone(tester, Size(width, 640));
        await pumpApp(tester, fakes, locale: Locale(language));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(PlayerChip)).width, greaterThan(40));
      });
    }
  });

  testWidgets('counts who is here, and says so while it is not known', (
    tester,
  ) async {
    fakes.matchmaking.games = const [
      GameTraffic(game: GameKind.carrom, openRooms: 2, searching: 0),
      GameTraffic(game: GameKind.snakes, openRooms: 5, searching: 1),
    ];
    await open(tester);
    expect(find.text('–'), findsNWidgets(3));
    fakes.online.everyone.value = const Online({
      'ali': Doing(DoingWhat.menu),
      'b': Doing(DoingWhat.play, game: GameKind.carrom),
      'c': Doing(DoingWhat.cpu, game: GameKind.kat),
      'd': Doing(DoingWhat.lobby),
    });
    await tester.pumpAndSettle();
    final strip = find.byType(LiveStrip);
    for (final number in ['4', '2', '7']) {
      expect(
        find.descendant(of: strip, matching: find.text(number)),
        findsOneWidget,
      );
    }
    fakes.connectivity.online.value = false;
    await tester.pumpAndSettle();
    expect(find.text('–'), findsNWidgets(3));
  });

  testWidgets('steps back into a game, and asks again when home is back', (
    tester,
  ) async {
    fakes.ongoing.going = const [
      Ongoing.match(tournamentCode: 'CUP234', stage: _stage, isStarted: false),
      Ongoing.watch(
        matchId: 'm1',
        stage: _stage,
        first: 'Sara',
        second: 'Omar',
      ),
    ];
    final app = await open(tester);
    expect(find.text('Your semi-final is ready'), findsOneWidget);
    expect(find.text('Sara vs Omar'), findsOneWidget);
    await tap(tester, 'Friday cup');
    expect(app.path.last, '/t/CUP234');
    fakes.ongoing.going = [];
    await app.back();
    expect(find.text('Friday cup'), findsNothing);
    expect(fakes.ongoing.asked, 2);
  });

  testWidgets('ends a search at once, and brings it back if that failed', (
    tester,
  ) async {
    fakes.ongoing.going = const [_search];
    fakes.rooms.failure = const NetworkFailure();
    await open(tester);
    final cross = find.bySemanticsLabel('Cancel the search');
    await tester.tap(cross);
    await tester.pumpAndSettle();
    expect(find.text('Looking for a player'), findsOneWidget);
    expect(find.textContaining('Could not reach'), findsOneWidget);
    fakes.rooms.failure = null;
    await tester.tap(cross);
    await tester.pumpAndSettle();
    expect(fakes.rooms.left, ['r1', 'r1']);
    expect(find.text('Looking for a player'), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('joins with a code or a whole link', (tester) async {
    final app = await open(tester);
    await tap(tester, 'Join');
    await tester.enterText(find.byType(EditableText), 'ab2');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(find.text('AB2'), findsOneWidget);
    expect(find.text('Codes have 6 letters and numbers.'), findsOneWidget);
    await tester.enterText(
      find.byType(EditableText),
      'https://gamenight.fawadiqbal.dev/join/abc234',
    );
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(app.path, [AppScreen.home.path, '/join/ABC234']);
  });

  testWidgets('a guest is reminded to save, until they hide it', (
    tester,
  ) async {
    fakes = FakeServices(account: guest);
    await open(tester);
    expect(find.byType(LockMark), findsNWidgets(3));
    await tester.tap(find.bySemanticsLabel('Hide for now'));
    await tester.pumpAndSettle();
    expect(find.text('Save your progress'), findsNothing);
    await tester.pump(const Duration(seconds: 6));

    final again = FakeServices(account: guest)
      ..settings.values.addAll(fakes.settings.values)
      ..clock.advance(const Duration(days: 4));
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, again);
    expect(find.text('Save your progress'), findsOneWidget);
  });

  testWidgets('shows news from the team once', (tester) async {
    fakes.config.kept.value = const AppConfig(
      announcements: [
        Announcement(
          id: 'n1',
          title: 'Carrom weekend',
          buttonLabel: 'Look',
          buttonLink: '#/activities',
        ),
        Announcement(id: 'n2', title: 'Hello', buttonLabel: 'Go'),
      ],
    );
    final app = await open(tester);
    expect(find.text('Go'), findsNothing);
    await tap(tester, 'Look');
    expect(app.path.last, AppScreen.activities.path);
    await app.back();
    await tester.tap(find.bySemanticsLabel('Hide this').first);
    await tester.pumpAndSettle();
    expect(find.text('Carrom weekend'), findsNothing);
    expect(find.text('Hello'), findsOneWidget);
  });

  for (final (name, size, scale, language) in const [
    ('a small phone with large text', Size(320, 568), 2.0, 'en'),
    ('a small phone with large text in Urdu', Size(320, 568), 2.0, 'ur'),
    ('a phone on its side', Size(844, 390), 1.0, 'en'),
    ('a tablet', Size(1024, 1366), 1.0, 'en'),
  ]) {
    testWidgets('fits $name', (tester) async {
      fakes = FakeServices(account: guest)
        ..ongoing.going = const [_search]
        ..progress.kept.value = sampleProgress(coins: 1234567, level: 24);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      usePhone(tester, size);
      await pumpApp(tester, fakes, locale: Locale(language));
      await tester.scrollUntilVisible(find.byType(TileGrid), 100);
      await tester.pumpAndSettle();
    });
  }
}
