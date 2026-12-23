import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/friend_samples.dart';
import '../support/pump_app.dart';
import '../support/reward_samples.dart';
import '../support/samples.dart';
import '../support/store_samples.dart';

const double _buttons = 48;

/// Android phones with back, home and recents buttons on the screen.
void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.profile.kept.value = aliProfile;
    fakes.store.keptPrices.value = samplePrices;
    fakes.store.keptStore.value = sampleStore;
    fakes.progress.kept.value = sampleProgress().copyWith(nextRewardDay: 3);
    fakes.rewards.month.value = sampleCalendar;
  });

  void hold(WidgetTester tester, Size size, FakeViewPadding edges) {
    usePhone(tester, size);
    tester.view
      ..padding = edges
      ..viewPadding = edges;
  }

  /// Everything the app draws, its sheets included.
  Rect app(WidgetTester tester) => tester.getRect(find.byType(Navigator).first);

  MediaQueryData told(WidgetTester tester) =>
      MediaQuery.of(tester.element(find.byType(Navigator).first));

  const upright = FakeViewPadding(top: 24, bottom: _buttons);

  for (final size in const [Size(360, 640), Size(390, 844)]) {
    for (final screen in AppScreen.values.where((s) => !s.signedOut)) {
      testWidgets('${screen.path} ends above the buttons, $size', (
        tester,
      ) async {
        hold(tester, size, upright);
        final running = await pumpApp(tester, fakes);
        await running.open(screen.path);
        expect(tester.takeException(), isNull);
        expect(app(tester).bottom, size.height - _buttons);
        expect(told(tester).padding.bottom, 0);
        expect(told(tester).size.height, size.height - _buttons);
      });
    }
  }

  testWidgets('a sheet ends above the buttons', (tester) async {
    hold(tester, const Size(390, 844), upright);
    await pumpApp(tester, fakes);
    showGameSheet<void>(
      tester.element(find.byType(PlayerChip)),
      builder: (_) => const GameSheet(child: SizedBox(height: 2000)),
    ).ignore();
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(GameSheet)).bottom,
      lessThanOrEqualTo(844 - _buttons),
    );
  });

  testWidgets('the keyboard takes the place of the buttons', (tester) async {
    hold(tester, const Size(390, 844), upright);
    await pumpApp(tester, fakes);
    tester.view
      ..padding = const FakeViewPadding(top: 24)
      ..viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    // Together they come to the keyboard's height.
    expect(told(tester).viewInsets.bottom, 300 - _buttons);
    expect(app(tester).bottom, 844 - _buttons);
  });

  testWidgets('the buttons beside a phone on its side', (tester) async {
    hold(tester, const Size(390, 844), upright);
    await pumpApp(tester, fakes);
    final before = tester.state(find.byType(Navigator).first);
    tester.view.physicalSize = const Size(844, 390);
    const edges = FakeViewPadding(left: 30, top: 24, right: _buttons);
    tester.view
      ..padding = edges
      ..viewPadding = edges;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(app(tester), const Rect.fromLTRB(0, 0, 844 - _buttons, 390));
    // The camera is still the page's to keep clear of.
    expect(told(tester).padding.left, 30);
    expect(tester.state(find.byType(Navigator).first), same(before));
  });

  testWidgets('the phone draws white buttons on the strip', (tester) async {
    hold(tester, const Size(390, 844), upright);
    await pumpApp(tester, fakes);
    final style = SystemChrome.latestStyle!;
    expect(style.systemNavigationBarIconBrightness, Brightness.light);
    expect(style.systemNavigationBarContrastEnforced, isFalse);
    // What the top of the screen looks like stays the phone's choice.
    expect(style.statusBarIconBrightness, isNull);
  });

  testWidgets('a gesture bar leaves the app the whole screen', (tester) async {
    const edges = FakeViewPadding(top: 24, bottom: 24);
    hold(tester, const Size(390, 844), edges);
    await pumpApp(tester, fakes);
    expect(app(tester).bottom, 844);
    expect(told(tester).padding.bottom, 24);
  });

  testWidgets('an iPhone on its side keeps its whole screen', (tester) async {
    const edges = FakeViewPadding(left: 59, right: 59, bottom: 21);
    hold(tester, const Size(844, 390), edges);
    await pumpApp(tester, fakes);
    expect(app(tester), const Rect.fromLTRB(0, 0, 844, 390));
    expect(told(tester).padding.left, 59);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
