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
import '../../support/store_samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  final mine = sampleProgress(
    coins: 460,
    gems: 45,
    luckyLeft: 3,
  ).copyWith(challenges: sampleChallenges, nextRewardDay: 3, streak: 2);

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = mine;
    fakes.store.keptPrices.value = samplePrices;
    fakes.rewards
      ..kept.value = sampleActivities
      ..month.value = sampleCalendar;
  });

  Future<TestApp> start(WidgetTester tester, [String tab = 'daily']) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open('/activities/$tab');
    // The day to collect never stops moving.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    return app;
  }

  Future<void> press(WidgetTester tester, Finder what) async {
    await Scrollable.ensureVisible(tester.element(what), alignment: .5);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(what);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  Finder inside(Type type, String text) =>
      find.descendant(of: find.byType(type), matching: find.text(text));

  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('the daily reward is taken in one tap', (tester) async {
    await start(tester);
    expect(find.text('Daily reward, day 3'), findsOneWidget);
    expect(find.text('40 coins'), findsOneWidget);
    await press(tester, inside(DailyCard, 'Claim'));
    expect(fakes.progress.done, ['daily']);
    expect(
      tester.widget<RewardPop>(find.byType(RewardPop)).title,
      'Day 3 reward',
    );
    await finish(tester);
  });

  testWidgets('a missed day says that a freeze saves the streak', (
    tester,
  ) async {
    fakes.progress.kept.value = mine.copyWith(freezesNeeded: 2);
    await start(tester);
    expect(find.textContaining('You missed 2 days'), findsOneWidget);
  });

  testWidgets('once taken, it shows the streak', (tester) async {
    fakes.progress.kept.value = mine.copyWith(
      claimedToday: true,
      nextRewardDay: null,
      streak: 9,
    );
    await start(tester);
    expect(find.text('9-day streak 🔥'), findsOneWidget);
    final card = tester.widget<DailyCard>(find.byType(DailyCard));
    expect((card.done, card.action), (2, null));
  });

  testWidgets('leads to the calendar and Lucky dice', (tester) async {
    final app = await start(tester);
    await press(tester, find.text('December calendar'));
    expect(app.path.last, '/calendar');
  });

  testWidgets('swaps a challenge at once while it is free', (tester) async {
    await start(tester);
    expect(find.text('Free swap'), findsNWidgets(2));
    await press(tester, find.text('Free swap').first);
    expect(fakes.progress.done, ['swap play3']);
    expect(find.text('New challenge'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('asks before a swap costs gems, and stops after three', (
    tester,
  ) async {
    fakes.progress.kept.value = mine.copyWith(
      swapCost: SwapCost.gems,
      swapsUsed: 2,
    );
    await start(tester);
    await press(tester, find.text('Swap for 5 gems').first);
    expect(fakes.progress.done, isEmpty);
    await press(tester, find.text('Tap to spend 5 gems'));
    expect(fakes.progress.done, ['swap play3']);
    fakes.progress.kept.value = mine.copyWith(swapsUsed: 3);
    await finish(tester);
    expect(find.text('No swaps left today'), findsOneWidget);
    expect(find.text('Swap for 5 gems'), findsNothing);
  });

  testWidgets('missions show what is ready, under way and taken', (
    tester,
  ) async {
    await start(tester);
    expect(inside(ActivityRow, '1/2'), findsOneWidget);
    expect(inside(ActivityRow, 'Claimed'), findsOneWidget);
    expect(find.text('Resets in 12h 0m'), findsOneWidget);
    await press(tester, inside(ActivityRow, 'Claim'));
    expect(fakes.rewards.taken, ['d_win1']);
    await finish(tester);
  });

  testWidgets('a milestone is one row, at the first tier not taken', (
    tester,
  ) async {
    await start(tester, 'milestones');
    expect(find.byType(ActivityRow), findsNWidgets(2));
    expect(find.text('Play 50 games'), findsOneWidget);
    expect(find.text('Tier 2 of 2'), findsOneWidget);
    expect(find.text('All tiers done'), findsOneWidget);
  });

  testWidgets('tabs lead to the week', (tester) async {
    await start(tester);
    await press(tester, find.text('Weekly'));
    expect(find.text('Play 15 games'), findsOneWidget);
    expect(find.byType(DailyCard), findsNothing);
  });

  testWidgets('a claim that fails says why', (tester) async {
    fakes.progress.failure = const NetworkFailure();
    await start(tester);
    await press(tester, inside(DailyCard, 'Claim'));
    expect(find.byType(RewardPop), findsNothing);
    expect(find.byType(ToastCard), findsOneWidget);
    await finish(tester);
  });
}
