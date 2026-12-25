import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app.dart';
import 'package:game_night/app/looks.dart';
import 'package:game_night/features/shell/start_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';
import '../support/samples.dart';

void main() {
  setUpAll(loadFonts);

  /// The board, the mode and the dice that [screen] shows.
  (Board, Brightness, DiceSkin) lookOf(WidgetTester tester, Finder screen) {
    final context = tester.element(screen.first);
    return (
      GameColors.of(context).board,
      Theme.of(context).brightness,
      WornDice.of(context),
    );
  }

  void setPhone(WidgetTester tester, Brightness mode) {
    tester.platformDispatcher.platformBrightnessTestValue = mode;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  for (final phone in Brightness.values) {
    final first = (Board.midnight, phone, DiceSkin.classic);

    testWidgets('midnight and classic dice on a ${phone.name} phone', (
      tester,
    ) async {
      setPhone(tester, phone);
      // Nobody is signed in.
      await pumpApp(tester, FakeServices());
      expect(lookOf(tester, find.byType(Navigator)), first);
    });

    testWidgets('a new player keeps that on a ${phone.name} phone', (
      tester,
    ) async {
      setPhone(tester, phone);
      final fakes = FakeServices(account: ali);
      // As the server answers for a new player.
      fakes.progress.kept.value = sampleProgress().copyWith(
        equipped: {'theme': 'midnight', 'dice': 'classic'},
      );
      await pumpApp(tester, fakes);
      expect(lookOf(tester, find.byType(Navigator)), first);
    });

    testWidgets('the start screen is midnight on a ${phone.name} phone', (
      tester,
    ) async {
      setPhone(tester, phone);
      await tester.pumpWidget(const StartScreen());
      await tester.pump(const Duration(milliseconds: 300));
      expect(lookOf(tester, find.byType(StartPage)), first);
    });
  }

  testWidgets('the app follows the phone until a mode is chosen', (
    tester,
  ) async {
    setPhone(tester, Brightness.light);
    await pumpApp(tester, FakeServices(account: ali));
    Brightness shown() => lookOf(tester, find.byType(Navigator)).$2;
    expect(shown(), Brightness.light);

    // While the app is open.
    setPhone(tester, Brightness.dark);
    await tester.pumpAndSettle();
    expect(shown(), Brightness.dark);

    final ref = ProviderScope.containerOf(
      tester.element(find.byType(GameNightApp)),
    );
    ref.read(modeProvider.notifier).choose(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(shown(), Brightness.light);

    ref.read(modeProvider.notifier).choose(ThemeMode.system);
    await tester.pumpAndSettle();
    expect(shown(), Brightness.dark);
  });
}
