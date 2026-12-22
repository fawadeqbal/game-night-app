import 'package:flutter_test/flutter_test.dart';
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
      ..month.value = sampleCalendar
      ..gives = const Reward(money: Money(coins: 65));
  });

  Future<void> start(WidgetTester tester) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open('/calendar');
    await tester.pumpAndSettle();
  }

  CalendarTile tile(WidgetTester tester, int day) => tester
      .widgetList<CalendarTile>(find.byType(CalendarTile))
      .elementAt(day - 1);

  Future<String> claim(WidgetTester tester) async {
    await tester.tap(find.text('Claim'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    final title = tester.widget<RewardPop>(find.byType(RewardPop)).title;
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    return title;
  }

  testWidgets('shows the month, and takes the next reward', (tester) async {
    await start(tester);
    expect(find.text('Day 9'), findsOneWidget);
    expect(find.text('Your reward for today'), findsOneWidget);
    expect(find.byType(CalendarTile), findsNWidgets(31));
    expect(tile(tester, 8).state, CalendarTileState.taken);
    expect(tile(tester, 9).state, CalendarTileState.now);
    expect(tile(tester, 10).state, CalendarTileState.later);
    expect(
      tile(tester, 14).spokenLabel,
      'Day 14, Silver, Rare, Owned: +15 gems',
    );
    expect(await claim(tester), 'Day 9');
    expect(fakes.rewards.taken, ['calendar']);
  });

  testWidgets('once taken, it says how the month goes', (tester) async {
    fakes.rewards.month.value = sampleCalendar.copyWith(claimedToday: true);
    await start(tester);
    expect(find.text('See you tomorrow'), findsOneWidget);
    expect(find.text('8 of 31 collected'), findsOneWidget);
    expect(find.text('Claim'), findsNothing);
  });

  testWidgets('says when every reward was taken', (tester) async {
    fakes.rewards.month.value = sampleCalendar.copyWith(claims: 31);
    await start(tester);
    expect(find.text('All done!'), findsOneWidget);
  });

  testWidgets('a look the player has gives gems, and says so', (tester) async {
    fakes.rewards.month.value = sampleCalendar.copyWith(claims: 13);
    await start(tester);
    expect(find.text('A rare reward is waiting'), findsOneWidget);
    expect(await claim(tester), 'You have Silver, so gems instead');
  });
}
