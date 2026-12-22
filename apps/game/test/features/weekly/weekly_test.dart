import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';
import '../../support/tournament_samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress();
    fakes.tournaments
      ..own.value = const []
      ..public.value = const [];
    fakes.weekly.kept.value = const [];
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<TestApp> start(WidgetTester tester, String at) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(at);
    await settle(tester);
    return app;
  }

  Future<void> press(WidgetTester tester, String label) async {
    final what = find.text(label);
    await tester.ensureVisible(what);
    await settle(tester);
    await tester.tap(what);
    await settle(tester);
  }

  group('making one', () {
    setUp(() {
      fakes.tournaments.current = cupWith(
        sampleCup(startsAt: DateTime(2026, 12, 25, 21)),
      );
    });

    testWidgets('says what it means first', (tester) async {
      await start(tester, '/t/CUP234');
      await press(tester, 'Repeat');
      expect(
        find.textContaining(RegExp(r'^Every Friday at 9:00\sPM a new')),
        findsOne,
      );
      expect(fakes.weekly.asked, isEmpty);
      await press(tester, 'Play every week');
      expect(fakes.weekly.asked, ['make cup-CUP234 Asia/Karachi']);
      expect(find.text('It now comes back every week'), findsOne);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('stays open with why it did not work', (tester) async {
      fakes.weekly.failure = const RuleFailure('most', 'Stop one first.');
      await start(tester, '/t/CUP234');
      await press(tester, 'Repeat');
      await press(tester, 'Play every week');
      expect(find.text('Stop one first.'), findsOne);
    });

    testWidgets('needs a start time', (tester) async {
      fakes.tournaments.current = cupWith(sampleCup());
      await start(tester, '/t/CUP234');
      expect(find.text('Repeat'), findsNothing);
    });

    testWidgets('is only for the organiser', (tester) async {
      fakes.tournaments.current = cupWith(
        sampleCup(hostId: 'sara', startsAt: DateTime(2026, 12, 25, 21)),
      );
      await start(tester, '/t/CUP234');
      expect(find.text('Repeat'), findsNothing);
    });

    testWidgets('is not offered before the server can', (tester) async {
      fakes.weekly.kept.value = null;
      await start(tester, '/t/CUP234');
      expect(find.text('Repeat'), findsNothing);
    });
  });

  group('on the tournaments page', () {
    testWidgets('shows the champions, and its organiser can pause and stop', (
      tester,
    ) async {
      fakes.weekly.kept.value = [sampleWeekly()];
      await start(tester, '/tournaments');
      expect(
        find.textContaining(RegExp(r'^Every Friday at 9:00\sPM')),
        findsOne,
      );
      await press(tester, 'Friday cup');
      expect(find.byType(PlayerRow), findsNWidgets(2));
      expect(find.text('Invite me every week'), findsNothing);
      await press(tester, 'Pause');
      expect(fakes.weekly.asked, ['week off']);
      await press(tester, 'Stop for good');
      expect(fakes.weekly.asked, hasLength(1));
      await press(tester, 'Tap again to stop it');
      expect(fakes.weekly.asked.last, 'stop week');
      expect(find.text('It no longer comes back'), findsOne);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a player can do without the invites, and open it', (
      tester,
    ) async {
      fakes.weekly.kept.value = [sampleWeekly(hostId: 'sara')];
      final app = await start(tester, '/tournaments');
      await press(tester, 'Friday cup');
      expect(find.text('Pause'), findsNothing);
      await press(tester, 'Off');
      expect(fakes.weekly.asked, ['week invited false']);
      await press(tester, "Open this week's");
      expect(app.path.last, '/t/CUP234');
    });
  });
}
