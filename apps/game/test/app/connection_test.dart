import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';
import '../support/samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<void> goOffline(WidgetTester tester) async {
    fakes.connectivity.online.value = false;
    await tester.pumpAndSettle();
  }

  Future<void> goOnline(WidgetTester tester) async {
    fakes.connectivity.online.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('says so while offline, and for a moment when back', (
    tester,
  ) async {
    usePhone(tester);
    await pumpApp(tester, fakes);
    expect(find.byType(ConnectionBar), findsNothing);
    await goOffline(tester);
    expect(find.text("You're offline. Reconnecting…"), findsOneWidget);
    await goOnline(tester);
    expect(find.text('Back online'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(ConnectionBar), findsNothing);
  });

  testWidgets('covers nothing, also behind a notch', (tester) async {
    usePhone(tester);
    tester.view.padding = const FakeViewPadding(top: 47);
    addTearDown(tester.view.resetPadding);
    await pumpApp(tester, fakes);
    final before = tester.getTopLeft(find.byType(PlayerChip)).dy;
    await goOffline(tester);
    final bar = tester.getRect(find.byType(ConnectionBar));
    expect(bar.top, 0);
    expect(
      tester.getTopLeft(find.text("You're offline. Reconnecting…")).dy,
      greaterThanOrEqualTo(47),
    );
    // As far under the bar as it was under the notch.
    final after = tester.getTopLeft(find.byType(PlayerChip)).dy;
    expect(after - bar.bottom, before - 47);
  });

  testWidgets('comes in without a jump', (tester) async {
    usePhone(tester);
    tester.view.padding = const FakeViewPadding(top: 47);
    addTearDown(tester.view.resetPadding);
    await pumpApp(tester, fakes);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    fakes.connectivity.online.value = false;
    var last = tester.getTopLeft(find.byType(PlayerChip)).dy;
    for (var frame = 0; frame < 24; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final now = tester.getTopLeft(find.byType(PlayerChip)).dy;
      expect(now, inInclusiveRange(last, last + 8));
      last = now;
    }
    expect(last, greaterThan(70));
  });

  testWidgets('an online game opens by itself once the phone is back', (
    tester,
  ) async {
    usePhone(tester);
    final app = await pumpApp(tester, fakes);
    await goOffline(tester);
    await tester.tap(find.text('Quick match'));
    await tester.pumpAndSettle();
    expect(find.text('Quick match needs the internet'), findsOneWidget);
    await goOnline(tester);
    expect(find.text('Quick match needs the internet'), findsNothing);
    expect(app.path.last, '/quick');
    // Open now, so it stays when the connection drops again.
    await goOffline(tester);
    expect(find.text('Quick match needs the internet'), findsNothing);
  });

  testWidgets('offers the games that work offline', (tester) async {
    usePhone(tester);
    final app = await pumpApp(tester, fakes);
    await goOffline(tester);
    await app.open('/ranked');
    await tester.tap(find.text('Vs computer'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/cpu');
    await app.back();
    await tester.tap(find.text('Pass one phone around'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/offline');
  });

  testWidgets('says how old the numbers are, only while offline', (
    tester,
  ) async {
    usePhone(tester);
    fakes.progress.kept.value = sampleProgress(coins: 1500);
    await pumpApp(tester, fakes);
    await tester.tap(find.byType(MenuButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved on this phone'), findsNothing);
    await goOffline(tester);
    expect(find.textContaining('Saved on this phone: 12:00'), findsOneWidget);
    fakes.clock.advance(const Duration(days: 2));
    await goOnline(tester);
    await goOffline(tester);
    expect(find.textContaining('Saved on this phone: Dec 22'), findsOneWidget);
  });

  testWidgets('what failed offline is asked again when back', (tester) async {
    usePhone(tester);
    fakes.history.fairness = const Err(NetworkFailure());
    final app = await pumpApp(tester, fakes);
    await goOffline(tester);
    await app.open('/fair');
    expect(find.text('Try again'), findsOneWidget);
    fakes.history.fairness = const Ok(
      DiceFairness(
        everyone: [170, 165, 181, 160, 172, 168],
        mine: [10, 12, 9, 11, 13, 8],
        days: 30,
      ),
    );
    await goOnline(tester);
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsNothing);
    expect(find.byType(FaceBars), findsWidgets);
  });

  for (final language in ['en', 'ur']) {
    testWidgets('fits a small phone with large text ($language)', (
      tester,
    ) async {
      usePhone(tester, const Size(320, 568));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await pumpApp(tester, fakes, locale: Locale(language));
      await goOffline(tester);
      await app.open('/quick');
      expect(tester.takeException(), isNull);
    });
  }
}
