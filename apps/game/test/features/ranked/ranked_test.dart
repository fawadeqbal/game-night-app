import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _rules = SeasonRules(
  rewards: {
    RankTier.bronze: Money(coins: 100),
    RankTier.silver: Money(coins: 250),
    RankTier.gold: Money(coins: 500, gems: 5),
    RankTier.diamond: Money(coins: 1000, gems: 15),
  },
  minGames: 5,
  carryPercent: 25,
  carryMost: 300,
);

const _fresh = RankedSeason(
  season: '2026-12',
  daysLeft: 9,
  points: 0,
  bestPoints: 0,
  record: PlayRecord(games: 0, wins: 0),
  tier: RankTier.bronze,
  players: 0,
  medals: [],
);

SeasonRow _row(int place, String id, String name, int points, RankTier tier) =>
    SeasonRow(
      place: place,
      userId: id,
      name: name,
      points: points,
      tier: tier,
      record: PlayRecord(games: 14, wins: place == 1 ? 11 : 1),
      isMe: id == ali.id,
    );

final List<SeasonRow> _table = [
  _row(1, 'sara', 'Sara', 1240, RankTier.diamond),
  _row(2, 'bilal', 'Bilal', 815, RankTier.gold),
  _row(3, 'hina', 'Hina', 420, RankTier.silver),
  _row(9, ali.id, 'Ali', 320, RankTier.silver),
];

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(coins: 1200, gems: 5, level: 7);
    fakes.seasons.kept.value = _fresh;
    fakes.seasons.table('2026-12').value = const [];
  });

  void hasPlayed() {
    fakes.seasons
      ..kept.value = _fresh.copyWith(
        points: 320,
        bestPoints: 340,
        tier: RankTier.silver,
        record: const PlayRecord(games: 14, wins: 8),
        place: 9,
        players: 41,
        medals: const [SeasonMedal(season: '2026-10', place: 2)],
      )
      ..keptRules.value = _rules
      ..table('2026-12').value = _table
      ..table('2026-11').value = _table;
  }

  Future<TestApp> start(
    WidgetTester tester,
    String at, {
    Look look = Look.base,
  }) async {
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(at);
    return app;
  }

  for (final look in Look.values) {
    testWidgets('look like the web (${look.name})', (tester) async {
      final app = await start(tester, '/ranked', look: look);
      await look.check(tester, 'competitive/ranked-setup-full', within: .2);
      await app.open('/season');
      // The web was shot without its tabs.
      await look.check(
        tester,
        'competitive/season-full',
        within: look == Look.small ? .4 : .3,
      );
    });
  }

  group('ranked', () {
    testWidgets('shows the tier, the next one and the reward', (tester) async {
      hasPlayed();
      await start(tester, '/ranked');
      expect(find.text('Silver'), findsOneWidget);
      expect(find.text('320 points · #9 of 41'), findsOneWidget);
      expect(find.text('380 points to Gold'), findsOneWidget);
      expect(find.text('🥈 October 2026'), findsOneWidget);
      expect(find.text("You're #9 of 41 in December"), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp('Season reward so far: 250 coins', multiLine: true),
        ),
        findsOneWidget,
      );
    });

    testWidgets('says how many games the reward still needs', (tester) async {
      fakes.seasons.keptRules.value = _rules;
      await start(tester, '/ranked');
      expect(find.textContaining('Play 5 more ranked games'), findsOneWidget);
    });

    testWidgets('a match starts at the coin tables', (tester) async {
      final app = await start(tester, '/ranked');
      await tester.tap(find.text('Play ranked'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/quick');
    });

    testWidgets('says why nothing is there and tries again', (tester) async {
      fakes.seasons.kept.value = null;
      await start(tester, '/ranked');
      await tester.pumpAndSettle();
      fakes.seasons.kept.answer = const Ok(_fresh);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('300 points to Silver'), findsOneWidget);
    });
  });

  group('the season', () {
    testWidgets('has a table for everyone and for friends', (tester) async {
      hasPlayed();
      fakes.seasons.table('2026-12', friendsOnly: true).value = const [];
      await start(tester, '/season');
      expect(find.text('Sara'), findsOneWidget);
      expect(find.text('1 win in 14'), findsNWidgets(3));
      expect(find.byType(StandingGap), findsOneWidget);
      expect(find.text('🥇'), findsNothing);
      await tester.tap(find.text('Friends'));
      await tester.pumpAndSettle();
      expect(
        find.text('None of your friends played ranked then.'),
        findsOneWidget,
      );
    });

    testWidgets('gives medals once a month is over', (tester) async {
      hasPlayed();
      await start(tester, '/season');
      await tester.tap(find.text('Nov'));
      await tester.pumpAndSettle();
      expect(find.text('🥇'), findsOneWidget);
    });

    testWidgets('a link opens a month', (tester) async {
      hasPlayed();
      await start(tester, '/season/2026-11');
      expect(find.text('🥇'), findsOneWidget);
    });

    testWidgets('shows what each tier pays', (tester) async {
      hasPlayed();
      await start(tester, '/season/rewards');
      expect(find.text('From 300 points · you are here'), findsOneWidget);
      expect(find.textContaining('at least 5 ranked games'), findsOneWidget);
      expect(find.textContaining('25% of your points'), findsOneWidget);
    });

    testWidgets('keeps how the ones before ended', (tester) async {
      hasPlayed();
      fakes.seasons.keptHistory.value = [
        PastSeason(
          season: '2026-11',
          players: 28,
          podium: _table.take(3).toList(),
          mine: const SeasonResult(
            season: '2026-11',
            points: 420,
            tier: RankTier.silver,
            games: 16,
            place: 4,
            reward: Money(coins: 250),
          ),
        ),
        const PastSeason(season: '2026-10', players: 1, podium: []),
      ];
      await start(tester, '/season/past');
      expect(find.text('You finished #4 with 420 points'), findsOneWidget);
      expect(find.text('28 players'), findsOneWidget);
      expect(find.text("You didn't play ranked that season."), findsOneWidget);
    });
  });

  testWidgets('a season that ended is celebrated once', (tester) async {
    hasPlayed();
    fakes.seasons
      ..keptHistory.value = const []
      ..ended = const [
        SeasonResult(
          season: '2026-11',
          points: 820,
          tier: RankTier.gold,
          games: 20,
          place: 2,
          reward: Money(coins: 500, gems: 25),
        ),
      ];
    final app = await start(tester, '/ranked');
    await tester.pumpAndSettle();
    expect(find.text('#2 in Gold'), findsOneWidget);
    await tester.tap(find.text('See final standings'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/season/past');
    expect(find.text('#2 in Gold'), findsNothing);
  });
}
