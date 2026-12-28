import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';

import '../support/fake_services.dart';
import '../support/friend_samples.dart';
import '../support/looks.dart';
import '../support/pump_app.dart';
import '../support/reward_samples.dart';
import '../support/samples.dart';
import '../support/store_samples.dart';

/// Every screen of the app, for someone who uses a screen reader, needs large
/// letters or misses small buttons.
void main() {
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.carrom.load();
  });

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.profile.kept.value = aliProfile;
    fakes.store.keptPrices.value = samplePrices;
    fakes.store.keptStore.value = sampleStore;
    fakes.store.keptOdds.value = sampleOdds;
    fakes.progress.kept.value = sampleProgress(
      coins: 12460,
      gems: 45,
    ).copyWith(challenges: sampleChallenges, nextRewardDay: 3, luckyLeft: 3);
    fakes.rewards.kept.value = sampleInviteActivities;
    fakes.rewards.month.value = sampleCalendar;
    fakes.dailyShot.kept.value = sampleDaily();
    fakes.dailyShot.keptBoard.value = sampleDailyBoard;
  });

  Future<void> check(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  }

  final screens = [
    for (final screen in AppScreen.values)
      if (!screen.signedOut) screen.path,
    '/new/carrom',
    '/quick/double_six',
    '/cpu/double_six',
    '/cpu/carrom',
    '/training/carrom-1-08',
    '/shot',
    '/shot/play',
    '/shot/answer',
    '/offline/kat',
  ];

  for (final (look, scale) in [
    (Look.base, 1.0),
    (Look.small, 1.3),
    (Look.small, 2.0),
  ]) {
    group('${look.name}, letters at $scale:', () {
      for (final screen in screens) {
        testWidgets(screen, (tester) async {
          look.wear(tester, fakes);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final handle = tester.ensureSemantics();
          final app = await pumpApp(tester, fakes);
          await app.open(screen);
          await check(tester);
          handle.dispose();
        });
      }
    });
  }

  for (final game in ['double_six', 'snakes', 'kat', 'carrom']) {
    testWidgets('a game of $game', (tester) async {
      Look.base.wear(tester, fakes);
      fakes.settings.values['training_offered_ali'] = 'yes';
      final handle = tester.ensureSemantics();
      final app = await pumpApp(tester, fakes);
      await app.open('/cpu/$game');
      await tester.ensureVisible(find.text('START PRACTICE').last);
      await tester.tap(find.text('START PRACTICE').last);
      await tester.pumpAndSettle();
      expect(find.byType(GameBar), findsOne);
      await check(tester);
      handle.dispose();
    });
  }
}
