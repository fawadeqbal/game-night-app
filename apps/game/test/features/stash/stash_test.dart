import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/reward_samples.dart';
import '../../support/samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress();
    fakes.rewards
      ..waiting.value = sampleStash
      ..gives = const Reward(money: Money(coins: 150));
  });

  Future<TestApp> start(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    await app.open('/stash');
    await tester.pumpAndSettle();
    return app;
  }

  Finder claim(String title) => find.descendant(
    of: find.widgetWithText(OfferRow, title),
    matching: find.byType(GameButton),
  );

  Future<void> press(WidgetTester tester, Finder what) async {
    await Scrollable.ensureVisible(tester.element(what), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('says how much waits, and takes all of it at once', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('3 rewards waiting'), findsOneWidget);
    expect(find.text('2 h ago'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    await press(tester, find.text('Claim all'));
    expect(fakes.rewards.taken, ['all']);
    expect(
      tester.widget<RewardPop>(find.byType(RewardPop)).title,
      '3 rewards claimed',
    );
  });

  testWidgets('takes one reward, or one activity', (tester) async {
    await start(tester);
    await press(tester, claim('Play 10 games'));
    expect(fakes.rewards.taken, ['m_games_1']);
    expect(find.byType(RewardPop), findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();

    final buttons = find.text('Claim');
    expect(buttons, findsNWidgets(3));
    await press(tester, buttons.at(1));
    expect(fakes.rewards.collected, [2]);
  });

  testWidgets('a claim that fails says why, and can be tried again', (
    tester,
  ) async {
    fakes.rewards.failure = const RuleFailure('rule', 'They are busy');
    await start(tester);
    await press(tester, claim('Play 10 games'));
    expect(find.byType(RewardPop), findsNothing);
    expect(find.byType(ToastCard), findsOneWidget);
    fakes.rewards.failure = null;
    await press(tester, claim('Play 10 games'));
    expect(fakes.rewards.taken, ['m_games_1']);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
  });

  testWidgets('with nothing waiting it shows where rewards come from', (
    tester,
  ) async {
    fakes.rewards.waiting.value = Stash(
      waiting: const [],
      activities: const [],
      recent: sampleStash.recent,
    );
    final app = await start(tester);
    expect(find.text('Nothing waiting'), findsOneWidget);
    expect(find.text('Claimed lately'), findsOneWidget);
    expect(find.text('Claim'), findsNothing);
    await press(tester, find.text('Open the shop'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/store');
  });

  testWidgets('activities of a known form are in the language of the player', (
    tester,
  ) async {
    await start(tester, locale: const Locale('ur'));
    expect(find.text('10 گیمز کھیلیں'), findsOneWidget);
  });
}
