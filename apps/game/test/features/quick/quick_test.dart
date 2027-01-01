import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
    await loadAllLookArt();
  });

  late FakeServices fakes;

  /// The room of a search, or of the match once Sara sat down.
  RoomSnapshot room({bool isFound = false}) => RoomSnapshot(
    room:
        sampleRoom(
          stake: 5000,
          status: isFound ? RoomStatus.playing : RoomStatus.lobby,
        ).copyWith(
          kind: RoomKind.quick,
          pot: isFound ? 10000 : 0,
          loadUntil: isFound ? DateTime(2026, 12, 23) : null,
        ),
    players: [aliInRoom, if (isFound) saraInRoom],
  );

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(
      coins: 12480,
      gems: 36,
      level: 24,
    );
    fakes.rooms.current = room();
  });

  Future<TestApp> start(
    WidgetTester tester, {
    String at = '/quick/double_six',
    Look look = Look.base,
  }) async {
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(at);
    return app;
  }

  /// A search never settles.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  Future<TestApp> search(WidgetTester tester, {Look look = Look.base}) async {
    final app = await start(tester, look: look);
    await tap(tester, find.text('PLAY'));
    return app;
  }

  final looking = find.text('Looking for a player');

  group('the tables', () {
    // Their cards have pictures of their own, so they are compared with
    // themselves.
    for (final look in Look.values) {
      testWidgets('look as designed (${look.name})', (tester) async {
        final app = await start(tester, at: '/quick', look: look);
        await look.checkOwn('games');
        await app.open('/quick/double_six');
        await look.checkOwn('tables');
      });
    }

    testWidgets('go to the right one once the coins are known', (tester) async {
      final progress = fakes.progress.kept.value;
      fakes.progress.kept.value = null;
      await start(tester);
      fakes.progress.kept.value = progress;
      await tester.pumpAndSettle();
      final deck = tester.getRect(find.byType(CardDeck));
      final card = tester.getRect(find.text('Skyline Terrace'));
      expect(card.center.dx, closeTo(deck.center.dx, 1));
      await tap(tester, find.text('PLAY'));
      expect(fakes.matchmaking.finds, ['double_six 5000']);
    });

    testWidgets('come after the game', (tester) async {
      fakes.matchmaking.games = const [
        GameTraffic(game: GameKind.doubleSix, openRooms: 1, searching: 4),
      ];
      final app = await start(tester, at: '/quick');
      expect(find.text('Pick a game, then a table'), findsOne);
      await tester.tap(find.byType(DockButton));
      await tester.pumpAndSettle();
      expect(app.path.last, '/quick/double_six');
    });

    testWidgets('begin at the biggest one the coins are enough for', (
      tester,
    ) async {
      await start(tester);
      await tap(tester, find.text('PLAY'));
      expect(fakes.matchmaking.finds, ['double_six 5000']);
    });

    testWidgets('say how busy they are, and which is popular', (tester) async {
      fakes.matchmaking.busy = const [
        TableTraffic(stake: 5000, waiting: 3, playing: 2),
      ];
      await start(tester);
      expect(find.text('2 playing · 3 waiting'), findsOne);
      expect(find.text('POPULAR'), findsOne);
      // Asked again now and then.
      fakes.matchmaking.busy = const [
        TableTraffic(stake: 5000, waiting: 1, playing: 6),
      ];
      await tester.pump(const Duration(seconds: 21));
      await tester.pump();
      expect(find.text('6 playing · 1 waiting'), findsOne);
    });

    testWidgets('that cost too much say what is missing', (tester) async {
      await start(tester);
      await tester.fling(find.byType(CardDeck), const Offset(-300, 0), 800);
      await tester.pumpAndSettle();
      expect(find.text('LOCKED'), findsOne);
      await tap(tester, find.byType(DockButton));
      expect(fakes.matchmaking.finds, isEmpty);
      expect(looking, findsNothing);
      await tester.pump(const Duration(seconds: 20));
    });

    testWidgets('of Snakes have a board to choose', (tester) async {
      await start(tester, at: '/quick/snakes');
      await tester.tap(find.text('Hard'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('PLAY'));
      expect(fakes.matchmaking.finds.single, endsWith(' hard'));
    });
  });

  testWidgets('a game without coin tables is played at the free one', (
    tester,
  ) async {
    fakes.config.kept.value = withTicTacToe;
    await start(tester, at: '/quick/tic_tac_toe');
    expect(find.text('Free table'), findsWidgets);
    expect(find.text('Just for fun'), findsOne);
    expect(find.textContaining('Ranked'), findsNothing);
    await tap(tester, find.text('PLAY'));
    expect(fakes.matchmaking.finds, ['tic_tac_toe 0']);
  });

  group('a search', () {
    for (final look in Look.values) {
      testWidgets('looks like the web (${look.name})', (tester) async {
        await search(tester, look: look);
        await look.check(tester, 'modes/searching', within: .5);
      });
    }

    testWidgets('counts the time and keeps the seat', (tester) async {
      await search(tester);
      fakes.clock.advance(const Duration(seconds: 72));
      await tester.pump(const Duration(seconds: 1));
      expect(looking, findsOne);
      expect(find.text('1:12'), findsOne);
      expect(fakes.matchmaking.kept, 0);
      await tester.pump(const Duration(seconds: 20));
      expect(fakes.matchmaking.kept, 1);
      expect(fakes.isAwake, isTrue);
    });

    testWidgets('shows the time above the buttons of a small phone', (
      tester,
    ) async {
      await search(tester, look: Look.small);
      fakes.clock.advance(const Duration(seconds: 40));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Play the computer'), findsOne);
      final time = tester.getRect(find.text('0:40'));
      final dock = tester.getRect(find.byType(ActionDock));
      expect(time.bottom, lessThan(dock.top));
    });

    testWidgets('goes on into the match once someone sits down', (
      tester,
    ) async {
      final app = await search(tester);
      await fakes.room.change(room(isFound: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(app.path, ['/', '/room/ABC234']);
      expect(find.text('Opponent found!'), findsOne);
      expect(find.text('Sara'), findsOne);
      expect(fakes.rooms.asked, isNot(contains('ready')));

      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('in the pot'), findsOne);

      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Get ready!'), findsOne);
      expect(fakes.rooms.asked, isNot(contains('ready')));

      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(GameFrame), findsOne);
      expect(find.byType(PotPill), findsOne);
      expect(fakes.rooms.asked, contains('ready'));
      expect(fakes.rooms.left, isEmpty);
    });

    for (final (name, leave) in [
      (
        'Cancel',
        (TestApp app, WidgetTester tester) async {
          await tester.tap(find.text('Cancel'));
        },
      ),
      (
        "the phone's Back",
        (TestApp app, WidgetTester tester) async {
          await tester.binding.handlePopRoute();
        },
      ),
    ]) {
      testWidgets('ends with $name, back at the tables', (tester) async {
        final app = await search(tester);
        await leave(app, tester);
        await settle(tester);
        expect(fakes.rooms.left, ['room-ABC234']);
        expect(app.path.last, '/quick/double_six');
        expect(find.text('PLAY'), findsOne);
      });
    }

    testWidgets('gives the seat back when another screen opens', (
      tester,
    ) async {
      final app = await search(tester);
      app.router.go('/');
      await settle(tester);
      await settle(tester);
      expect(fakes.rooms.left, ['room-ABC234']);
    });

    testWidgets('cancelled too late plays on and loses no coins', (
      tester,
    ) async {
      final app = await search(tester);
      // Sara sat down, and this phone doesn't know yet.
      fakes.rooms.current = room(isFound: true);
      await tap(tester, find.text('Cancel'));
      expect(fakes.rooms.left, isEmpty);
      expect(app.path.last, '/room/ABC234');
      await skipSteps(tester);
      expect(find.byType(GameFrame), findsOne);
    });

    testWidgets('cancelled before the seat came gives it back after', (
      tester,
    ) async {
      final wait = fakes.matchmaking.wait = Completer();
      await search(tester);
      await tap(tester, find.text('Cancel'));
      expect(find.text('PLAY'), findsOne);
      expect(fakes.rooms.left, isEmpty);
      wait.complete();
      await settle(tester);
      expect(fakes.rooms.left, ['room-ABC234']);
      expect(looking, findsNothing);
    });

    testWidgets('goes on by itself after the internet was gone', (
      tester,
    ) async {
      fakes.matchmaking.failure = const NetworkFailure();
      await search(tester);
      expect(looking, findsOne);
      fakes.matchmaking.failure = null;
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(fakes.matchmaking.finds, hasLength(2));
      await fakes.room.change(room(isFound: true));
      await settle(tester);
      expect(find.text('Opponent found!'), findsOne);
      await skipSteps(tester);
    });

    testWidgets('the server refuses goes back and says why', (tester) async {
      fakes.matchmaking.failure = const RuleFailure('not_enough_coins');
      await search(tester);
      expect(find.text('PLAY'), findsOne);
      expect(find.byType(ToastCard), findsOne);
      await tester.pump(const Duration(seconds: 20));
    });

    testWidgets('looks again when the server cleared the table', (
      tester,
    ) async {
      await search(tester);
      await fakes.room.change(null);
      fakes.rooms.current = room();
      await settle(tester);
      expect(fakes.matchmaking.finds, hasLength(2));
      expect(looking, findsOne);
    });

    testWidgets('offers the computer after half a minute', (tester) async {
      final app = await search(tester);
      expect(find.text('Play the computer'), findsNothing);
      fakes.clock.advance(const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 1));
      await tap(tester, find.text('Play the computer'));
      await settle(tester);
      expect(find.byType(GameFrame), findsOne);
      expect(app.path.last, '/cpu/play');
      expect(fakes.rooms.left, ['room-ABC234']);
    });

    testWidgets('opened again from home goes on', (tester) async {
      final app = await start(tester, at: '/');
      app.navigation.open('/room/ABC234');
      await settle(tester);
      await settle(tester);
      expect(looking, findsOne);
      expect(fakes.matchmaking.finds, isEmpty);
      await tap(tester, find.text('Cancel'));
      expect(fakes.rooms.left, ['room-ABC234']);
      expect(app.path.last, '/quick/double_six');
    });
  });
}
