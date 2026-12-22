import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/leaderboard_samples.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.seasons.boards[GameKind.doubleSix] = FakeKept(sampleLeaders);
    fakes.seasons.lengths.value = const {5: 30, 10: 12};
  });

  Future<TestApp> start(WidgetTester tester) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open('/leaderboard');
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> press(WidgetTester tester, String what) async {
    await Scrollable.ensureVisible(
      tester.element(find.text(what)),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(what));
    await tester.pumpAndSettle();
  }

  Finder rowOf(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(StandingRow));

  testWidgets('your own line, the first three, and the rest', (tester) async {
    await start(tester);
    expect(find.text('Wins · everyone'), findsOne);
    // At the top, and in its place.
    expect(rowOf('Ali'), findsNWidgets(2));
    expect(find.text('10 games · 80% wins'), findsNWidgets(2));
    final podium = tester.widget<Podium>(find.byType(Podium));
    expect(
      [for (final p in podium.players) (p.name, p.score, p.placeLabel)],
      [('Sara', '21', '1st'), ('Omar', '17', '2nd'), ('Hina', '12', '3rd')],
    );
    expect(rowOf('Bilal'), findsOne);
  });

  testWidgets('faces are remembered, and asked for once more', (tester) async {
    final sara = sampleLeaders.firstWhere((line) => line.name == 'Sara').userId;
    fakes.settings.values['photos'] = '{"$sara":"sara/1.webp"}';
    fakes.profile.faces[sara] = 'sara/2.webp';
    await start(tester);
    expect(fakes.pictures.asked.map((address) => address.path).toSet(), {
      '/sara/1.webp',
      '/sara/2.webp',
    });
    expect(fakes.settings.values['photos'], '{"$sara":"sara/2.webp"}');
  });

  testWidgets('ranked by something else', (tester) async {
    await start(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('^Sort')));
    await tester.pumpAndSettle();
    await press(tester, 'Win rate');
    await press(tester, 'Show results');
    final podium = tester.widget<Podium>(find.byType(Podium));
    expect(
      (podium.players.first.name, podium.players.first.score),
      ('Ali', '80%'),
    );
    expect(podium.players.first.me, isTrue);
  });

  testWidgets('games of ten rolls count points', (tester) async {
    await start(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('^Sort')));
    await tester.pumpAndSettle();
    await press(tester, '10');
    await press(tester, 'Show results');
    expect(fakes.seasons.asked?.rolls, 10);
    expect(find.text('Total points · everyone · 10 rolls each'), findsOne);
    await tester.tap(find.bySemanticsLabel(RegExp('^Sort')));
    await tester.pumpAndSettle();
    await press(tester, 'Reset');
    expect(find.text('Wins · everyone'), findsOne);
  });

  testWidgets('a week, with friends', (tester) async {
    await start(tester);
    await press(tester, '7 days');
    await press(tester, 'Friends');
    expect(fakes.seasons.asked, (
      since: DateTime(2026, 12, 15),
      scope: LeaderboardScope.friends,
      rolls: null,
    ));
  });

  testWidgets('only you among friends leads to finding some', (tester) async {
    fakes.seasons.boards[GameKind.doubleSix] = FakeKept([
      sampleLeader('Ali', games: 1, wins: 1),
    ]);
    final app = await start(tester);
    expect(find.byType(Podium), findsOne);
    await press(tester, 'Friends');
    await press(tester, 'Find friends');
    expect(app.path.last, '/friends');
  });

  testWidgets('a game nobody played, and you missing from one', (tester) async {
    fakes.seasons.boards[GameKind.carrom] = FakeKept(const []);
    fakes.seasons.boards[GameKind.snakes] = FakeKept(
      sampleLeaders.take(2).toList(),
    );
    await start(tester);
    await press(tester, 'Carrom');
    expect(find.textContaining('No one here yet'), findsOne);
    await press(tester, 'Snakes');
    expect(find.textContaining("You're not on this list yet"), findsOne);
  });

  testWidgets('ranked: points and tiers, without what does not count', (
    tester,
  ) async {
    fakes.seasons.table('2026-12').value = const [
      SeasonRow(
        place: 1,
        userId: 'sara',
        name: 'Sara',
        points: 740,
        record: PlayRecord(games: 20, wins: 12),
        tier: RankTier.gold,
      ),
      SeasonRow(
        place: 9,
        userId: 'ali',
        name: 'Ali',
        points: 120,
        record: PlayRecord(games: 6, wins: 2),
        tier: RankTier.bronze,
        isMe: true,
      ),
    ];
    final app = await start(tester);
    await press(tester, 'Played with me');
    await press(tester, 'Ranked');
    expect(find.text('Played with me'), findsNothing);
    expect(find.text('7 days'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('^Sort')), findsNothing);
    expect(find.text('Ranked points this season'), findsOne);
    expect(rowOf('Ali'), findsOne);
    expect(find.text('Bronze'), findsOne);
    await tester.tap(find.text('Season standings'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/season');
  });

  testWidgets('a tap on a player opens their profile', (tester) async {
    final app = await start(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('^1st, Sara')));
    await tester.pumpAndSettle();
    expect(app.path.last, '/u/sara');
  });

  testWidgets('no connection and no copy: a way to try again', (tester) async {
    fakes.seasons.boards.clear();
    await start(tester);
    expect(find.byType(StatePanel), findsOne);
    fakes.seasons.boards[GameKind.doubleSix]!.answer = Ok(sampleLeaders);
    await press(tester, 'Try again');
    expect(find.byType(Podium), findsOne);
  });

  for (final locale in const [Locale('en'), Locale('ur')]) {
    testWidgets('it fits at 200% in $locale', (tester) async {
      Look.small.wear(tester, fakes);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await pumpApp(tester, fakes, locale: locale);
      await app.open('/leaderboard');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(Podium), findsOne);
    });
  }
}
