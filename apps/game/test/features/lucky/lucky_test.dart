import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

LuckyPlay play(
  List<int> dice,
  LuckyHand hand, {
  int rollsLeft = 2,
  bool isDone = false,
  int playsLeft = 2,
  Reward reward = const Reward(money: Money(coins: 30)),
}) => LuckyPlay(
  id: 'p1',
  dice: dice,
  rollsLeft: rollsLeft,
  hand: hand,
  reward: reward,
  isDone: isDone,
  playsLeft: playsLeft,
);

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(luckyLeft: 3);
  });

  Future<void> start(WidgetTester tester) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open('/lucky');
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 3));
  }

  LuckyTable table(WidgetTester tester) =>
      tester.widget<LuckyTable>(find.byType(LuckyTable));
  PayTable pays(WidgetTester tester) =>
      tester.widget<PayTable>(find.byType(PayTable));

  testWidgets('rolls, keeps two dice, rolls the third and cashes in', (
    tester,
  ) async {
    fakes.progress.plays.addAll([
      play([4, 4, 2], LuckyHand.pair),
      play([4, 4, 4], LuckyHand.triple, rollsLeft: 1),
      play(
        [4, 4, 4],
        LuckyHand.triple,
        rollsLeft: 1,
        isDone: true,
        reward: const Reward(money: Money(coins: 80, gems: 2)),
      ),
    ]);
    await start(tester);
    expect(table(tester).onPressed, isNull);
    await press(tester, 'Roll · 3 free plays left');
    expect(pays(tester).lit, LuckyHand.pair.index);
    final before = [for (final die in table(tester).dice) die.throwId];

    await tester.tap(find.text('Keep').first);
    await tester.pump();
    await tester.tap(find.text('Keep').first);
    await tester.pump();
    await press(tester, 'Roll again, 2 left');
    expect(fakes.progress.done.last, 'roll p1 keeping 0 1');
    final after = [for (final die in table(tester).dice) die.throwId];
    expect(after, [before[0], before[1], before[2] + 1]);
    expect(find.text('Triple! 80 coins and 2 gems'), findsOneWidget);

    await tester.tap(find.text('Cash in'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    final pop = tester.widget<RewardPop>(find.byType(RewardPop));
    expect(pop.title, 'Triple!');
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('Play again, 2 left'), findsOneWidget);
    expect(find.text('Kept'), findsNothing);
  });

  testWidgets('at least one die has to roll', (tester) async {
    fakes.progress.plays.add(play([1, 2, 4], LuckyHand.none));
    await start(tester);
    await press(tester, 'Roll · 3 free plays left');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Keep').first);
      await tester.pump();
    }
    await press(tester, 'Roll again, 2 left');
    expect(fakes.progress.done, ['start']);
    expect(find.textContaining('Let go of at least one die'), findsOneWidget);
  });

  testWidgets('goes on with a play that was left open', (tester) async {
    fakes.progress.kept.value = sampleProgress(luckyLeft: 1).copyWith(
      lucky: play([6, 6, 1], LuckyHand.pair, rollsLeft: 0, playsLeft: 1),
    );
    await start(tester);
    expect([for (final die in table(tester).dice) die.face], [6, 6, 1]);
    expect(find.text('Cash in'), findsOneWidget);
    expect(find.textContaining('Roll again'), findsNothing);
  });

  testWidgets('a roll that fails says why and can be tried again', (
    tester,
  ) async {
    fakes.progress
      ..failure = const NetworkFailure()
      ..plays.addAll([
        play([1, 2, 4], LuckyHand.none),
        play([1, 2, 4], LuckyHand.none),
      ]);
    await start(tester);
    await press(tester, 'Roll · 3 free plays left');
    expect(find.byType(Notice), findsOneWidget);
    fakes.progress.failure = null;
    await press(tester, 'Roll · 3 free plays left');
    expect(find.text('Cash in'), findsOneWidget);
  });

  testWidgets('says when the plays of the day are over', (tester) async {
    fakes.progress.kept.value = sampleProgress();
    await start(tester);
    expect(find.textContaining('Come back tomorrow'), findsOneWidget);
    expect(find.text('Your inventory'), findsOneWidget);
  });
}
