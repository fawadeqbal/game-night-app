import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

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

  Finder item(String label) => find.widgetWithText(MenuItem, label);

  group('looks like the web', () {
    for (final (folder, size, mode) in const [
      ('base', Size(390, 844), 'light'),
      ('dark', Size(390, 844), 'dark'),
      ('small', Size(375, 667), 'light'),
      ('large', Size(412, 915), 'light'),
    ]) {
      testWidgets(folder, (tester) async {
        fakes.settings.values['mode'] = mode;
        await openMenu(tester, size: size);
        final diff = await screenAgainstWeb(tester, '$folder/home/menu.png');
        expect(diff.over, lessThan(.05), reason: '$diff');
      });
    }
  });

  testWidgets('every place opens, and Back goes home', (tester) async {
    final app = await openMenu(tester);
    final places = [
      for (final item in tester.widgetList<MenuItem>(find.byType(MenuItem)))
        item.label,
    ];
    expect(places, hasLength(28));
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
    MenuItem at(String label) => tester.widget(item(label));
    expect(at('Activities').count, 1);
    expect(at('Lucky dice').count, 3);
    expect(at('Inbox').count, 5);
    expect(at('Shop').hasNews, isTrue);
    expect(at('Wallet').hasNews, isFalse);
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
    expect(tester.widget<MenuItem>(item('Play')).isLocked, isFalse);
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
      expect(find.byType(MenuItem), findsNWidgets(28));
    });
  }
}
