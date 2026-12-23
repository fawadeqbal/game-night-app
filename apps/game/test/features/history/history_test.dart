import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/history_samples.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.history.kept.value = someGames;
  });

  Future<TestApp> start(WidgetTester tester) async {
    final app = await pumpApp(tester, fakes);
    await app.open('/history');
    return app;
  }

  Finder card(String label) => find.descendant(
    of: find.byType(StatCards),
    matching: find.ancestor(
      of: find.text(label),
      matching: find.byType(MergeSemantics),
    ),
  );

  testWidgets('what the games come to', (tester) async {
    await start(tester);
    for (final (value, label) in [
      ('5', 'Played'),
      ('3', 'Wins'),
      ('60%', 'Win rate'),
      ('2', 'Win streak now'),
    ]) {
      expect(
        find.descendant(of: card(label), matching: find.text(value)),
        findsOne,
        reason: label,
      );
    }
    expect(
      find.bySemanticsLabel('Last 5: Win, Win, Loss, Win, Draw'),
      findsOne,
    );
  });

  testWidgets('by day, each with its result', (tester) async {
    await start(tester);
    for (final day in ['Today', 'Yesterday', 'Saturday', 'Sun, Nov 22']) {
      expect(find.text(day), findsOne, reason: day);
    }
    expect(find.text('1st of 4'), findsOne);
    expect(find.text('Sara, Hina +1'), findsOne);
    expect(find.text('5,000'), findsOne);
    expect(find.text('Ranked'), findsOne);
  });

  testWidgets('only wins, only losses, only one game', (tester) async {
    await start(tester);
    await tester.tap(find.text('Losses'));
    await tester.pumpAndSettle();
    // Neither a loss nor a draw is a win.
    expect(find.byType(GameRow), findsNWidgets(2));
    await tester.tap(find.text('Snakes'));
    await tester.pumpAndSettle();
    expect(find.text('No losses here. Nice!'), findsOne);
    await tester.tap(find.text('All').last);
    await tester.pumpAndSettle();
    expect(find.byType(GameRow), findsOne);
  });

  testWidgets('a swipe shares the scorecard', (tester) async {
    await start(tester);
    // In the middle, clear of the bar at the top.
    await Scrollable.ensureVisible(
      tester.element(find.text('Hina')),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    await tester.drag(find.text('Hina'), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect('${fakes.sharing.done}', contains('/game/g3/'));
  });

  testWidgets('before the first game', (tester) async {
    fakes.history.kept.value = const [];
    await start(tester);
    expect(find.textContaining('No finished games yet'), findsOne);
  });

  for (final locale in const [Locale('en'), Locale('ur')]) {
    testWidgets('large text on a small phone, $locale', (tester) async {
      Look.small.wear(tester, fakes);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await pumpApp(tester, fakes, locale: locale);
      await app.open('/history');
      expect(tester.takeException(), isNull);
      expect(find.byType(GameRow), findsWidgets);
    });
  }
}
