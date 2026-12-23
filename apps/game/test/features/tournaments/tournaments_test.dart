import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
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
    fakes.progress.kept.value = sampleProgress(coins: 1200, gems: 5, level: 7);
    fakes.tournaments.own.value = const [];
    fakes.tournaments.public.value = const [];
  });

  Future<TestApp> start(
    WidgetTester tester,
    String at, {
    Look look = Look.base,
  }) async {
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(at);
    await tester.pumpAndSettle();
    return app;
  }

  group('the list', () {
    for (final look in Look.values) {
      testWidgets('none yet, in ${look.name}', (tester) async {
        await start(tester, '/tournaments', look: look);
        await look.check(tester, 'competitive/tournaments', within: .11);
      });
    }

    testWidgets('opens on what is going on, and tabs the rest', (tester) async {
      fakes.tournaments.own.value = [
        cupInList(
          sampleCup(
            name: 'Live cup',
            status: TournamentStatus.playing,
            rounds: 3,
          ),
          liveRound: 2,
        ),
        cupInList(
          sampleCup(
            code: 'OLD234',
            name: 'Old cup',
            hostId: 'sara',
            status: TournamentStatus.finished,
            championId: 'ali',
            championName: 'Ali',
          ),
        ),
      ];
      await start(tester, '/tournaments');
      expect(find.text('Live cup'), findsOne);
      expect(find.text('Semi-final · 4 players'), findsOne);
      expect(find.text('Old cup'), findsNothing);
      await tester.ensureVisible(find.text('History'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('Old cup'), findsOne);
      expect(find.text('You won it!'), findsOne);
      expect(find.text('Won by you'), findsOne);
    });

    testWidgets('joins a free one at once', (tester) async {
      fakes.tournaments.public.value = [
        cupInList(
          sampleCup(hostId: 'sara', name: 'Open cup'),
          joined: false,
          hostName: 'Sara',
        ),
      ];
      final app = await start(tester, '/tournaments');
      expect(find.text('By Sara'), findsOne);
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(fakes.tournaments.asked, ['join CUP234']);
      expect(app.path.last, '/t/CUP234');
    });

    testWidgets('offers notifications over the one just joined', (
      tester,
    ) async {
      fakes.alertPhone.access = AlertAccess.askable;
      fakes.tournaments.public.value = [
        cupInList(
          sampleCup(hostId: 'sara', name: 'Open cup'),
          joined: false,
          hostName: 'Sara',
        ),
      ];
      final app = await start(tester, '/tournaments');
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/t/CUP234');
      expect(find.text('Know when your match is ready'), findsOne);
      await tester.tap(find.text('Turn on notifications'));
      await tester.pumpAndSettle();
      expect(fakes.alerts.told, ['save']);
      expect(find.text('Know when your match is ready'), findsNothing);
    });

    testWidgets('shows one that costs coins before joining', (tester) async {
      fakes.tournaments.public.value = [
        cupInList(sampleCup(hostId: 'sara', fee: 100), joined: false),
      ];
      final app = await start(tester, '/tournaments');
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(fakes.tournaments.asked, isEmpty);
      expect(app.path.last, '/t/CUP234');
    });

    testWidgets('leads to the match that is ready', (tester) async {
      fakes.tournaments.own.value = [
        cupInList(sampleCup(status: TournamentStatus.playing), isMyTurn: true),
      ];
      fakes.ongoing.going = const [
        Ongoing.match(
          tournamentCode: 'CUP234',
          stage: MatchStage(
            tournament: "Ali's Cup",
            format: TournamentFormat.knockout,
            round: 2,
            rounds: 2,
          ),
          isStarted: false,
        ),
      ];
      final app = await start(tester, '/tournaments');
      expect(find.byType(MatchBanner), findsOne);
      expect(find.text('Final'), findsOne);
      await tester.tap(find.byType(MatchBanner));
      await tester.pumpAndSettle();
      expect(app.path.last, '/t/CUP234');
    });

    testWidgets('the organiser deletes one with a swipe', (tester) async {
      fakes.tournaments.own.value = [cupInList(sampleCup())];
      await start(tester, '/tournaments');
      await tester.drag(find.byType(TournamentCard), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text("Delete Ali's Cup?"), findsOne);
      fakes.tournaments.own.answer = const Ok([]);
      await tester.tap(find.text('Delete tournament'));
      await tester.pumpAndSettle();
      expect(fakes.tournaments.asked, ['leave cup-CUP234']);
      expect(find.text('Run a cup or a league'), findsOne);
    });
  });

  group('a new one', () {
    for (final look in Look.values) {
      testWidgets('starts like the web, in ${look.name}', (tester) async {
        await start(tester, '/tnew/double_six', look: look);
        await look.check(tester, 'competitive/tournament-new', within: .12);
      });
    }

    testWidgets('asks which game first', (tester) async {
      final app = await start(tester, '/tnew');
      expect(find.textContaining('Set up your tournament'), findsOne);
      expect(app.path.last, '/tnew');
    });

    testWidgets('says what a format comes to', (tester) async {
      await start(tester, '/tnew/kat');
      expect(
        find.textContaining('3 rounds: Quarter-final, Semi-final, Final'),
        findsOne,
      );
      await tester.tap(find.text('32'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('League'));
      await tester.pumpAndSettle();
      // Everyone plays everyone, so there can't be as many.
      expect(find.text('32'), findsNothing);
      expect(
        find.textContaining('12 players · 132 matches · 22 matchdays'),
        findsOne,
      );
    });

    testWidgets('is made public, then opens', (tester) async {
      fakes.tournaments.current = TournamentDetail(
        tournament: sampleCup(),
        players: const [],
        matches: const [],
      );
      final app = await start(tester, '/tnew/double_six');
      await tester.tap(find.byType(DockButton));
      await tester.pumpAndSettle();
      expect(fakes.tournaments.asked, [
        "create Ali's Cup knockout 8",
        'public true',
      ]);
      expect(app.path.last, '/t/CUP234');
    });
  });
}
