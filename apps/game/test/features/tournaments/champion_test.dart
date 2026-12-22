import 'package:flutter_test/flutter_test.dart';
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
  setUp(() => fakes = FakeServices(account: ali));

  StashItem prize(int id, String source, {int coins = 0, int gems = 0}) =>
      StashItem(
        id: id,
        at: fakes.clock.now(),
        source: source,
        reward: Reward(
          money: Money(coins: coins, gems: gems),
        ),
      );

  void waits(List<StashItem> items) {
    fakes.rewards.waiting.answer = Ok(
      Stash(waiting: items, activities: const [], recent: const []),
    );
    fakes.notifications.counts.value = WaitingCounts(stash: items.length);
  }

  /// The final between Ali and Sara, won by [champion].
  TournamentDetail cup(String champion, {Duration ago = Duration.zero}) =>
      cupWith(
        sampleCup(
          status: TournamentStatus.finished,
          rounds: 2,
          fee: 100,
          pot: 400,
          championId: champion,
          championName: champion == 'ali' ? 'Ali' : 'Sara',
        ).copyWith(finishedAt: fakes.clock.now().subtract(ago)),
        matches: [
          cupMatch(
            2,
            0,
            MatchStatus.done,
            first: 'ali',
            second: 'sara',
            score: champion == 'ali' ? (30, 25) : (25, 30),
            winnerId: champion,
          ).copyWith(id: 'match-1-0'),
        ],
      );

  Future<void> settle(WidgetTester tester, [int tenths = 8]) async {
    for (var i = 0; i < tenths; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<TestApp> start(WidgetTester tester, {Look look = Look.base}) async {
    look.wear(tester, fakes);
    fakes.progress.kept.answer = Ok(sampleProgress(coins: 100));
    final app = await pumpApp(tester, fakes);
    await settle(tester);
    return app;
  }

  testWidgets('the champion reads the final and collects every prize', (
    tester,
  ) async {
    fakes.tournaments.current = cup('ali');
    waits([
      prize(7, 'champion:CUP234', gems: 25),
      prize(8, 'prize:CUP234', coins: 280),
      prize(9, 'season:2026-11', coins: 50),
    ]);
    final app = await start(tester);
    expect(find.text('Champion!'), findsOneWidget);
    expect(find.text('You beat Sara 30 to 25 in the final'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('+280'), findsOneWidget);
    expect(find.text('+25'), findsOneWidget);

    await tester.tap(find.text('Share your win'));
    expect(fakes.sharing.done.single, contains("I won Ali's Cup"));

    waits([prize(9, 'season:2026-11', coins: 50)]);
    await tester.tap(find.text('Collect'));
    await settle(tester, 50);
    expect(fakes.rewards.collected, [7, 8]);
    expect(find.text('Champion!'), findsNothing);

    // Once on this phone.
    app.navigation.open('/t/CUP234');
    await settle(tester);
    expect(find.byType(CelebrationMoment), findsNothing);
  });

  testWidgets('a prize taken on another phone is no problem', (tester) async {
    fakes.tournaments.current = cup('ali');
    waits([prize(7, 'champion:CUP234', gems: 25)]);
    await start(tester);
    fakes.rewards.failure = const NetworkFailure();
    await tester.tap(find.text('Collect'));
    await settle(tester);
    expect(find.text('Champion!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));

    waits([]);
    await tester.tap(find.text('Collect'));
    await settle(tester, 12);
    expect(find.text('Champion!'), findsNothing);
  });

  testWidgets('second place has its own moment when it paid', (tester) async {
    fakes.tournaments.current = cup('sara');
    waits([prize(8, 'prize:CUP234', coins: 120)]);
    await start(tester);
    expect(find.text('Runner-up!'), findsOneWidget);
    expect(find.text('Sara won the final 30 to 25'), findsOneWidget);
    expect(find.text('Share your win'), findsNothing);
  });

  testWidgets('a title is news for a day, second place without a prize never', (
    tester,
  ) async {
    waits([]);
    for (final (detail, isNews) in [
      (cup('ali'), true),
      (cup('ali', ago: const Duration(days: 2)), false),
      (cup('sara'), false),
    ]) {
      fakes.tournaments.current = detail;
      final prize = CupPrize.of(
        detail,
        userId: 'ali',
        waiting: const [],
        now: fakes.clock.now(),
      );
      expect(prize != null, isNews);
    }
    fakes.tournaments.current = cup('ali');
    final app = await start(tester);
    expect(find.byType(CelebrationMoment), findsNothing);
    app.navigation.open('/t/CUP234');
    await settle(tester);
    expect(find.text('Champion!'), findsOneWidget);
    await tester.tap(find.text('Great!'));
    await settle(tester);
    expect(find.byType(CelebrationMoment), findsNothing);
  });

  testWidgets('it follows the results of the final', (tester) async {
    RoomSnapshot room(RoomStatus status, (int, int) score) => RoomSnapshot(
      room: sampleRoom(name: "Ali's Cup · Final", status: status).copyWith(
        matchId: 'match-1-0',
        round: 1,
        updatedAt: fakes.clock.now(),
        turnSeat: status == RoomStatus.playing ? 0 : null,
      ),
      players: [
        aliInRoom.copyWith(score: score.$1),
        saraInRoom.copyWith(score: score.$2),
      ],
    );
    fakes.rooms.current = room(RoomStatus.playing, (0, 0));
    fakes.tournaments.current = cup('ali');
    waits([]);
    final app = await start(tester);
    app.navigation.open('/room/ABC234');
    await settle(tester);
    waits([prize(7, 'champion:CUP234', gems: 25)]);
    await fakes.room.change(room(RoomStatus.finished, (30, 25)));
    await settle(tester);
    expect(find.byType(ResultHero), findsOneWidget);
    expect(find.byType(CelebrationMoment), findsNothing);
    await settle(tester, 30);
    expect(find.byType(CelebrationMoment), findsOneWidget);
  });
}
