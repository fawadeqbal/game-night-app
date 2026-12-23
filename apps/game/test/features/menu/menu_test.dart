import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';
import '../../support/store_samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(
      coins: 12450,
      gems: 36,
      level: 24,
      intoLevel: 50,
      luckyLeft: 3,
      claimedToday: true,
    );
    fakes.notifications.counts.value = const WaitingCounts(activities: 1);
  });

  Future<TestApp> openMenu(
    WidgetTester tester, {
    Size? size,
    Locale locale = const Locale('en'),
  }) async {
    size == null ? usePhone(tester) : usePhone(tester, size);
    final app = await pumpApp(tester, fakes, locale: locale);
    await tester.tap(find.byType(MenuButton));
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  int menuCount(WidgetTester tester) => tester
      .widget<MenuButton>(find.byType(MenuButton, skipOffstage: false))
      .count;

  Finder item(String label) => find.widgetWithText(MenuItem, label);

  int countAt(WidgetTester tester, String label) =>
      tester.widget<MenuItem>(item(label)).count;

  // The menu is arranged in another way than the web's, so it isn't compared
  // with it.
  for (final isInBrowser in [false, true]) {
    testWidgets('no tile is alone in its row (browser: $isInBrowser)', (
      tester,
    ) async {
      fakes.isInBrowser = isInBrowser;
      await openMenu(tester);
      final rows = <double, int>{};
      for (final tile in find.byType(MenuItem).evaluate()) {
        final top = tester.getTopLeft(find.byWidget(tile.widget)).dy;
        rows[top] = (rows[top] ?? 0) + 1;
      }
      expect(rows.values, everyElement(greaterThan(1)));
      expect(rows, hasLength(8));
    });
  }

  testWidgets('nothing scrolls under the close button', (tester) async {
    await openMenu(tester);
    final close = tester.getRect(find.byType(SheetCloseButton));
    await tester.drag(find.byType(MenuPlayer), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(SheetCloseButton)), close);
    final list = tester.getRect(
      find.ancestor(
        of: find.byType(MenuPlayer),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    expect(list.top, greaterThanOrEqualTo(close.bottom));
  });

  testWidgets('every place opens, and Back goes home', (tester) async {
    final app = await openMenu(tester);
    final places = [
      for (final item in tester.widgetList<MenuItem>(find.byType(MenuItem)))
        item.label,
    ];
    expect(places, hasLength(29));
    Navigator.of(tester.element(find.byType(MenuSwitch).first)).pop();
    await tester.pumpAndSettle();
    for (final place in places.where((place) => place != 'Join')) {
      await tester.tap(find.byType(MenuButton));
      await tester.pumpAndSettle();
      await tap(tester, item(place));
      expect(app.path, hasLength(2), reason: place);
      await app.back();
      expect(app.path, ['/'], reason: place);
    }
  });

  testWidgets('Join asks for the code', (tester) async {
    await openMenu(tester);
    await tap(tester, item('Join'));
    expect(find.byType(MenuItem), findsNothing);
    expect(find.byType(GameField), findsOneWidget);
  });

  testWidgets('says what waits where', (tester) async {
    fakes.notifications.byCategory.value = const {
      NotificationCategory.friends: 2,
      NotificationCategory.games: 3,
    };
    await openMenu(tester);
    expect(countAt(tester, 'Activities'), 1);
    expect(countAt(tester, 'Lucky dice'), 3);
    expect(countAt(tester, 'Inbox'), 5);
    expect(countAt(tester, 'Shop'), 0);
    expect(countAt(tester, 'Wallet'), 0);
  });

  group('the shop', () {
    testWidgets('has a badge only while its free coins wait', (tester) async {
      fakes.store.keptStore.value = sampleStore.copyWith(
        giftReadyAt: fakes.clock.now().add(const Duration(hours: 1)),
      );
      await openMenu(tester);
      expect(countAt(tester, 'Shop'), 0);
      fakes.clock.advance(const Duration(hours: 1));
      await tester.pump(const Duration(hours: 1, seconds: 2));
      await tester.pumpAndSettle();
      expect(countAt(tester, 'Shop'), 1);
      // Taken: the next ones come later.
      fakes.store.keptStore.value = sampleStore.copyWith(
        giftReadyAt: fakes.clock.now().add(const Duration(hours: 4)),
      );
      await tester.pumpAndSettle();
      expect(countAt(tester, 'Shop'), 0);
    });
  });

  testWidgets('today and the stash count what their screens show', (
    tester,
  ) async {
    const reward = Reward(money: Money(coins: 10));
    Activity step(int tier) => Activity(
      id: 'm$tier',
      kind: ActivityKind.milestone,
      title: 'Play',
      icon: '🎲',
      reward: reward,
      tier: tier,
      metric: 'games',
      progress: 1,
    );
    fakes.progress.kept.value = sampleProgress(claimedToday: false);
    // The server counts both steps, and only the first can be taken now.
    fakes.notifications.counts.value = const WaitingCounts(
      stash: 2,
      activities: 2,
    );
    fakes.rewards.kept.value = Activities(
      all: [step(1), step(2)],
      dayEnds: DateTime(2026, 12, 23),
      weekEnds: DateTime(2026, 12, 27),
    );
    await openMenu(tester);
    expect(countAt(tester, 'Activities'), 2);
    expect(countAt(tester, 'Stash'), 3);
    // Two prizes, one activity and today's reward, each once.
    expect(menuCount(tester), 4);
  });

  testWidgets('the menu button counts only what the player can open', (
    tester,
  ) async {
    fakes.notifications.byCategory.value = const {
      NotificationCategory.games: 3,
    };
    fakes.config.kept.value = const AppConfig(off: {'lucky'});
    await openMenu(tester);
    // The activity: not the switched off Lucky dice, nor the inbox.
    expect(menuCount(tester), 1);
  });

  testWidgets('nothing waits, no badge', (tester) async {
    fakes.progress.kept.value = sampleProgress(claimedToday: true);
    fakes.notifications.counts.value = const WaitingCounts();
    await openMenu(tester);
    expect(menuCount(tester), 0);
    expect(find.byType(CountBadge), findsNothing);
  });

  testWidgets('hides what is switched off', (tester) async {
    fakes.config.kept.value = const AppConfig(off: {'lucky', 'clubs'});
    await openMenu(tester);
    expect(item('Lucky dice'), findsNothing);
    expect(item('Clubs'), findsNothing);
    expect(item('Friends'), findsOneWidget);
  });

  testWidgets('a guest sees what an account opens', (tester) async {
    fakes = FakeServices(account: guest);
    final app = await openMenu(tester);
    expect(tester.widget<MenuItem>(item('Ranked')).isLocked, isTrue);
    expect(tester.widget<MenuItem>(item('Create room')).isLocked, isFalse);
    await tap(tester, item('Ranked'));
    expect(app.path.last, AppScreen.ranked.path);
    expect(find.text('Create my account'), findsWidgets);
  });

  testWidgets('dark mode and sound change in place, and are kept', (
    tester,
  ) async {
    await openMenu(tester);
    await tap(tester, find.text('Dark mode'));
    expect(find.text('Light mode'), findsOneWidget);
    final menu = tester.element(find.byType(MenuSwitch).first);
    expect(Theme.of(menu).brightness, Brightness.dark);
    await tap(tester, find.text('Sound on'));
    expect(find.text('Sound off'), findsOneWidget);
    expect(fakes.settings.values, {'mode': 'dark', 'sound': 'off'});
  });

  for (final language in ['en', 'ur']) {
    testWidgets('fits a small phone with large text ($language)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openMenu(
        tester,
        size: const Size(320, 568),
        locale: Locale(language),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(MenuItem), findsNWidgets(29));
    });
  }
}
