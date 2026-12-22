import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';
import '../../support/tournament_samples.dart';

const _omar = Account(id: 'omar', isGuest: false, chosenName: 'Omar');

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  RoomSnapshot room(
    RoomStatus status, {
    List<String> ready = const [],
    (int, int) score = (0, 0),
    int round = 0,
  }) => RoomSnapshot(
    room: sampleRoom(name: "Ali's Cup · Semi-final", status: status).copyWith(
      matchId: 'match-1-0',
      round: round,
      updatedAt: fakes.clock.now(),
      turnSeat: status == RoomStatus.playing ? 0 : null,
      state: {if (ready.isNotEmpty) 'ready': ready},
    ),
    players: [
      aliInRoom.copyWith(score: score.$1),
      saraInRoom.copyWith(score: score.$2),
    ],
  );

  /// The tournament, with the match of the room at [matchRound].
  TournamentDetail cup({
    int matchRound = 1,
    MatchStatus status = MatchStatus.playing,
    String? winnerId,
    (int, int)? score,
    bool walkover = false,
    int replays = 0,
    TournamentFormat format = TournamentFormat.knockout,
  }) => cupWith(
    sampleCup(status: TournamentStatus.playing, rounds: 2, format: format),
    matches: [
      TournamentMatch(
        id: 'match-1-0',
        round: matchRound,
        slot: 0,
        status: status,
        first: MatchSide(userId: 'ali', name: 'Ali', score: score?.$1),
        second: MatchSide(userId: 'sara', name: 'Sara', score: score?.$2),
        winnerId: winnerId,
        walkover: walkover,
        replays: replays,
      ),
    ],
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<TestApp> lobby(
    WidgetTester tester, {
    List<String> ready = const [],
    Look look = Look.base,
    Locale locale = const Locale('en'),
  }) async {
    fakes.tournaments.current ??= cup(status: MatchStatus.ready);
    fakes.rooms.current = room(RoomStatus.lobby, ready: ready);
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    app.navigation.open('/t/CUP234');
    await settle(tester);
    app.navigation.open('/room/ABC234');
    await settle(tester);
    return app;
  }

  /// Plays the match to its end, with [after] as the tournament then.
  Future<TestApp> finish(
    WidgetTester tester,
    TournamentDetail after, {
    (int, int) score = (30, 25),
  }) async {
    fakes.tournaments.current = cup();
    fakes.rooms.current = room(RoomStatus.playing, round: 1);
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    app.navigation.open('/room/ABC234');
    await settle(tester);
    fakes.tournaments.current = after;
    await fakes.room.change(room(RoomStatus.finished, score: score, round: 1));
    await settle(tester);
    return app;
  }

  group('before the match', () {
    testWidgets('it says what is played, and starts when both say so', (
      tester,
    ) async {
      await lobby(tester);
      expect(find.text('Match day'), findsOneWidget);
      expect(find.text("Ali's Cup · Semi-final"), findsOneWidget);
      expect(find.text('Not ready'), findsNWidgets(2));

      await tester.tap(find.text('Start match'));
      await tester.pump();
      expect(find.text('Ready'), findsOneWidget);
      expect(find.text("You're ready. Waiting for Sara"), findsOneWidget);
      await settle(tester);
      expect(fakes.rooms.asked, contains('start'));
      expect(find.text("You're ready. Waiting for Sara"), findsOneWidget);
    });

    testWidgets('a start that failed can be tried again', (tester) async {
      await lobby(tester);
      fakes.rooms.choiceFailure = const NetworkFailure();
      await tester.tap(find.text('Start match'));
      await settle(tester);
      expect(find.text('Start match'), findsOneWidget);
      expect(find.text('Not ready'), findsNWidgets(2));
    });

    testWidgets('the one who is awaited reads it', (tester) async {
      await lobby(tester, ready: ['sara']);
      expect(find.textContaining('Sara is ready.'), findsOneWidget);
    });

    testWidgets('a replay says so', (tester) async {
      fakes.tournaments.current = cup(status: MatchStatus.ready, replays: 1);
      await lobby(tester);
      expect(find.text('Replay'), findsOneWidget);
    });

    testWidgets('others in the tournament wait to watch', (tester) async {
      fakes = FakeServices(account: _omar);
      await lobby(tester, ready: ['sara']);
      expect(find.text('Sara is ready. Waiting for Ali'), findsOneWidget);
      expect(find.textContaining("You're watching"), findsOneWidget);
      expect(find.text('Start match'), findsNothing);
    });

    testWidgets('back to the tournament', (tester) async {
      final app = await lobby(tester);
      final back = find.text('Back to tournament');
      await Scrollable.ensureVisible(tester.element(back), alignment: .5);
      await tester.pump();
      await tester.tap(back);
      await settle(tester);
      expect(app.path, ['/', '/t/CUP234']);
    });

    for (final (look, locale) in [
      (Look.small, const Locale('ur')),
      (Look.large, const Locale('en')),
    ]) {
      testWidgets('it fits (${look.name}, $locale)', (tester) async {
        await lobby(tester, look: look, locale: locale);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('after the match', () {
    TournamentDetail done(
      String? winnerId, {
      int matchRound = 1,
      (int, int) score = (30, 25),
      bool walkover = false,
      TournamentFormat format = TournamentFormat.knockout,
    }) => cup(
      status: MatchStatus.done,
      matchRound: matchRound,
      winnerId: winnerId,
      score: score,
      walkover: walkover,
      format: format,
    );

    for (final (name, account, after, headline, line) in [
      ('through', ali, done('ali'), "You're through!", 'On to the final.'),
      ('champion', ali, done('ali', matchRound: 2), 'Champion!', 'You won'),
      ('out', ali, done('sara'), 'Knocked out', 'Good game!'),
      ('second', ali, done('sara', matchRound: 2), 'Runner-up', 'What a final'),
      (
        'awarded', _omar, done('sara', walkover: true), 'Sara goes through', //
        'The organiser awarded this match.',
      ),
      (
        'watched', _omar, done('ali'), 'Ali goes through', //
        'Ali beat Sara 30 to 25.',
      ),
      (
        'watched the final', _omar, done('ali', matchRound: 2), //
        'Ali is champion!', 'Ali beat Sara',
      ),
      (
        'league', ali, done('ali', format: TournamentFormat.league), //
        'Victory!', '3 points.',
      ),
      (
        'league draw', ali, done(null, format: TournamentFormat.league), //
        'Draw!', 'A point each.',
      ),
    ]) {
      testWidgets(name, (tester) async {
        fakes = FakeServices(account: account);
        final isDraw = after.matches.single.winnerId == null;
        final app = await finish(
          tester,
          after,
          score: isDraw ? (30, 30) : (30, 25),
        );
        expect(find.text(headline), findsOneWidget);
        expect(find.textContaining(line), findsOneWidget);
        expect(find.text('Rematch'), findsNothing);
        expect(find.text('Lobby'), findsNothing);
        await tester.pump(const Duration(seconds: 6));
        await tester.tap(find.byType(DockButton));
        await settle(tester);
        expect(app.path.last, '/t/CUP234');
      });
    }

    testWidgets('a tie in a knockout is played again', (tester) async {
      await finish(tester, cup(), score: (30, 30));
      expect(find.text("It's a tie!"), findsOneWidget);
      expect(find.textContaining('Replay the match to decide'), findsOneWidget);
      await tester.tap(find.text('Replay match'));
      await settle(tester);
      expect(find.text("You're ready. Waiting for Sara"), findsOneWidget);
    });

    testWidgets('it decides first, then tells', (tester) async {
      await finish(tester, cup());
      expect(find.text('Deciding…'), findsOneWidget);
      fakes.tournaments.change(done('ali'));
      await settle(tester);
      expect(find.text("You're through!"), findsOneWidget);
    });
  });

  group('watching', () {
    Future<TestApp> watch(WidgetTester tester) async {
      fakes.rooms.current = room(RoomStatus.playing, round: 1);
      Look.base.wear(tester, fakes);
      final app = await pumpApp(tester, fakes);
      app.navigation.open('/watch/match-1-0');
      await settle(tester);
      return app;
    }

    testWidgets('opens the room of the match, and leaves it freely', (
      tester,
    ) async {
      fakes = FakeServices(account: _omar);
      fakes.tournaments
        ..current = cup()
        ..room = 'ABC234';
      final app = await watch(tester);
      expect(app.path, ['/', '/room/ABC234']);
      await tester.pump(const Duration(seconds: 6));
      expect(find.byType(RoomStrip), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back to the menu'));
      await settle(tester);
      expect(app.path, ['/']);
    });

    testWidgets('watchers cheer, chat and see each other', (tester) async {
      fakes = FakeServices(account: _omar);
      fakes.tournaments
        ..current = cup()
        ..room = 'ABC234';
      await watch(tester);
      await tester.pump(const Duration(seconds: 6));
      fakes.room.tell(
        const RoomUpdate.watchers([
          RoomWatcher(userId: 'omar', name: 'Omar'),
          RoomWatcher(userId: 'zoya', name: 'Zoya'),
        ]),
      );
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(RegExp('2 people are watching')));
      await settle(tester);
      expect(find.text('Zoya'), findsOneWidget);
      Navigator.of(tester.element(find.text('Zoya'))).pop();
      await settle(tester);

      await tester.tap(find.bySemanticsLabel(RegExp('Send an emote')));
      await settle(tester);
      expect(find.text('Cheer them on'), findsOneWidget);
      await tester.tap(find.text('🔥'));
      await tester.pump();
      expect(fakes.room.sent.whereType<CheerSignal>(), [
        const RoomSignal.cheer(emoji: '🔥', name: 'Omar'),
      ]);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('players hear who came to watch', (tester) async {
      fakes.tournaments
        ..current = cup()
        ..room = 'ABC234';
      await watch(tester);
      const zoya = RoomWatcher(userId: 'zoya', name: 'Zoya');
      fakes.room.tell(const RoomUpdate.watchers([]));
      fakes.room.tell(const RoomUpdate.watchers([zoya]));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Zoya is watching'), findsOneWidget);
      await tester.pump(const Duration(seconds: 8));
    });

    testWidgets('a match without a room leads to its tournament', (
      tester,
    ) async {
      fakes.tournaments.current = cup(status: MatchStatus.ready);
      final app = await watch(tester);
      expect(find.text("This match hasn't started yet"), findsOneWidget);
      expect(app.path.last, '/t/CUP234');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('one nobody knows leads to the tournaments', (tester) async {
      final app = await watch(tester);
      expect(find.text('Match not found'), findsOneWidget);
      expect(app.path.last, '/tournaments');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('without a connection it can be tried again', (tester) async {
      fakes.tournaments
        ..failure = const NetworkFailure()
        ..room = 'ABC234';
      final app = await watch(tester);
      fakes.tournaments.failure = null;
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(app.path.last, '/room/ABC234');
    });
  });
}
