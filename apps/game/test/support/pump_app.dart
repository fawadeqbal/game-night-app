import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/local_session.dart';
import 'package:game_night/router/app_router.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_services.dart';

/// The whole app over [fakes], and a hand on its router.
Future<TestApp> pumpApp(
  WidgetTester tester,
  FakeServices fakes, {
  Locale locale = const Locale('en'),
  Random? chance,
}) async {
  // The dice on the title screen never stop rolling otherwise.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  final container = ProviderContainer(
    overrides: [
      servicesProvider.overrideWithValue(fakes.services),
      // Without another isolate, which a test's clock knows nothing of.
      thinkerProvider.overrideWithValue(
        (thought) async => thought.engine.choose(
          thought.state,
          Random(thought.seed),
          level: thought.level,
        ),
      ),
      if (chance != null) chanceProvider.overrideWithValue(chance),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ScreenShot(child: GameNightApp(locale: locale)),
    ),
  );
  await tester.pumpAndSettle();
  return TestApp(tester, container.read(routerProvider));
}

/// Taps through the steps before a game, to the board.
Future<void> skipSteps(WidgetTester tester) async {
  while (find.byType(StepPage).evaluate().isNotEmpty) {
    await tester.tap(find.byType(StepPage), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
}

final class TestApp {
  TestApp(this._tester, this.router);

  final WidgetTester _tester;
  final GoRouter router;

  AppNavigation get navigation => AppNavigation(router);

  /// From home to the screen on show.
  List<String> get path => navigation.path;

  Future<void> open(String location) async {
    navigation.open(location);
    await _tester.pumpAndSettle();
  }

  /// A link from outside the app.
  Future<void> link(String location) async {
    router.go(location);
    await _tester.pumpAndSettle();
  }

  /// The phone's own Back.
  Future<void> back() async {
    await _tester.binding.handlePopRoute();
    await _tester.pumpAndSettle();
  }
}
