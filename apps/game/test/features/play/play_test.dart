import 'dart:async';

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

const _sara = Account(id: 'sara', isGuest: false, chosenName: 'Sara');
const _omar = RoomPlayer(userId: 'omar', name: 'Omar', seat: 2);

/// Two or three players at Double six, the first to roll.
RoomSnapshot _game({
  int rolls = 3,
  int timer = 0,
  int rerolls = 1,
  List<RoomPlayer> players = const [aliInRoom, saraInRoom],
}) => RoomSnapshot(
  room: sampleRoom(
    code: 'MKEM2K',
    name: 'Friday night',
    status: RoomStatus.playing,
    rules: GameRules.doubleSix(
      results: rolls,
      timer: timer == 0 ? 15 : timer,
      rerolls: rerolls,
    ),
  ).copyWith(round: 1, turnSeat: 0),
  players: players,
);

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<TestApp> open(
    WidgetTester tester,
    RoomSnapshot room, {
    Look look = Look.base,
    Locale locale = const Locale('en'),
    bool isMoving = false,
  }) async {
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    fakes.rooms.current = room;
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    if (isMoving) {
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    }
    app.navigation.open('/room/mkem2k');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    // The banner of the first turn.
    await tester.pump(const Duration(seconds: 2));
    return app;
  }

  final roll = find.byType(RollButton);
  VoidCallback? onRoll(WidgetTester tester) =>
      tester.widget<RollButton>(roll).onPressed;

  /// From the throw until the board is ready for the next one.
  Future<void> land(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> rollIt(WidgetTester tester, List<int> dice) async {
    fakes.moves.dice.add(dice);
    await tester.tap(roll);
    await land(tester);
  }

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('your turn (${look.name})', (tester) async {
        await open(tester, _game(), look: look);
        await look.check(tester, 'double-six/your-turn', within: .2);
      });

      testWidgets('their turn (${look.name})', (tester) async {
        fakes = FakeServices(account: _sara);
        await open(tester, _game(), look: look);
        await look.check(tester, 'double-six/their-turn', within: .2);
      });

      testWidgets('double six (${look.name})', (tester) async {
        await open(tester, _game(), look: look);
        await rollIt(tester, [6, 6]);
        await look.check(tester, 'double-six/double-six-warning', within: .2);
      });

      testWidgets('three in Urdu (${look.name})', (tester) async {
        await open(
          tester,
          _game(players: const [aliInRoom, saraInRoom, _omar]),
          look: look,
          locale: const Locale('ur'),
        );
        await rollIt(tester, [3, 4]);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('one tap, one roll', () {
    testWidgets('locks until the room has the roll', (tester) async {
      await open(tester, _game(), isMoving: true);
      final answer = fakes.moves.wait = Completer();
      fakes.moves.dice.addAll([
        [2, 3],
        [1, 1],
      ]);
      await tester.tap(roll);
      await tester.pump();
      expect(onRoll(tester), isNull);
      await tester.tap(roll, warnIfMissed: false);
      await tester.tap(find.byType(DiceStage));
      expect(fakes.moves.seen, [null]);
      expect(fakes.room.sent, [
        const RoomSignal.rolling(seat: 0, userId: 'ali'),
      ]);

      answer.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('You scored 5'), findsNothing);
      expect(find.text('Roll 1 of 3'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('You scored 5'), findsOneWidget);
      expect(onRoll(tester), isNull);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Roll 2 of 3'), findsOneWidget);
      expect(onRoll(tester), isNotNull);

      fakes.moves.wait = null;
      await tester.tap(roll);
      await land(tester);
      expect(fakes.moves.seen, [null, 101]);
    });

    testWidgets('a refusal gives the dice back', (tester) async {
      await open(tester, _game());
      fakes.moves.failure = const NetworkFailure();
      await tester.tap(roll);
      await tester.pump();
      await tester.pump();
      expect(find.byType(ToastCard), findsOneWidget);
      expect(onRoll(tester), isNotNull);
      await tester.pump(const Duration(seconds: 20));
    });
  });

  testWidgets('a roll on another phone shows once', (tester) async {
    fakes = FakeServices(account: _sara);
    await open(tester, _game());
    expect(roll, findsNothing);
    fakes.room.tell(
      const RoomUpdate.signalled(RoomSignal.rolling(seat: 0, userId: 'ali')),
    );
    await tester.pump();
    expect(tester.widget<DiceStage>(find.byType(DiceStage)).isRolling, isTrue);
    unawaited(fakes.moves.theirRoll([4, 5]));
    await land(tester);
    expect(find.text('Ali scored 9'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
  });

  testWidgets('the dice, a double six and a cancel are heard', (tester) async {
    await open(tester, _game());
    fakes.sounds.played.clear();
    await rollIt(tester, [6, 6]);
    expect(
      fakes.sounds.played,
      containsAllInOrder(['classic/roll', 'classic/great']),
    );
    await rollIt(tester, [6, 6]);
    await rollIt(tester, [6, 6]);
    expect(fakes.sounds.played, contains('classic/loss'));
    // Once for every throw.
    expect(
      fakes.sounds.played.where((sound) => sound == 'classic/roll'),
      hasLength(3),
    );
  });

  testWidgets('chains, cancels and the chase', (tester) async {
    await open(tester, _game(rolls: 1), isMoving: true);
    await rollIt(tester, [6, 6]);
    expect(find.text('Double six! Roll again.'), findsOneWidget);
    expect(find.text('so far 12'), findsOneWidget);
    await rollIt(tester, [6, 6]);
    expect(find.text('Another double six! Roll again, carefully.'), findsOne);
    fakes.moves.dice.add([2, 1]);
    await tester.tap(roll);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.text('Chain finished: 27 points!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(roll, findsNothing);
    expect(find.text('= 27'), findsOneWidget);
    expect(
      tester.widget<GoalPill>(find.byType(GoalPill)).text,
      'Target 27 · Need *28* from 1 roll',
    );
  });

  testWidgets('the last roll lands before the game ends', (tester) async {
    await open(tester, _game(rolls: 1), isMoving: true);
    await rollIt(tester, [1, 2]);
    unawaited(fakes.moves.theirRoll([5, 4]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    expect(fakes.rooms.current!.room.status, RoomStatus.finished);
    expect(find.text('Sara scored 9'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(DiceStage), findsNothing);
  });

  testWidgets('time runs out', (tester) async {
    final room = _game();
    await open(
      tester,
      room.copyWith(
        room: room.room.copyWith(
          turnDeadline: fakes.clock.now().add(const Duration(seconds: 9)),
        ),
      ),
    );
    expect(find.text('9'), findsOneWidget);
    fakes.moves.dice.add([2, 2]);
    fakes.clock.advance(const Duration(seconds: 9));
    await tester.pump(const Duration(seconds: 8));
    expect(fakes.moves.lateCalls, 1);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(
      find.text('Time was up, so the dice rolled by themselves'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the seconds change on time', (tester) async {
    final room = _game();
    await open(
      tester,
      room.copyWith(
        room: room.room.copyWith(
          turnDeadline: fakes.clock.now().add(
            const Duration(milliseconds: 9300),
          ),
        ),
      ),
    );
    Future<void> wait(int milliseconds) {
      final time = Duration(milliseconds: milliseconds);
      fakes.clock.advance(time);
      return tester.pump(time);
    }

    expect(find.text('10'), findsOneWidget);
    await wait(310);
    expect(find.text('9'), findsOneWidget);
    await wait(1000);
    expect(find.text('8'), findsOneWidget);
  });

  testWidgets('says the board is ready', (tester) async {
    final room = _game();
    await open(
      tester,
      room.copyWith(
        room: room.room.copyWith(loadUntil: DateTime(2026, 12, 23)),
      ),
    );
    // Not before the steps are over.
    expect(find.text('Get ready!'), findsOneWidget);
    expect(fakes.rooms.asked, isEmpty);
    await skipSteps(tester);
    expect(fakes.rooms.asked, contains('ready'));
    expect(find.text("Waiting for everyone's game to open"), findsOneWidget);
    expect(onRoll(tester), isNull);
    unawaited(fakes.room.change(room));
    await tester.pump(const Duration(seconds: 1));
    expect(onRoll(tester), isNotNull);
  });

  for (final look in [Look.base, Look.small]) {
    testWidgets('ten rolls leave the button in the middle (${look.name})', (
      tester,
    ) async {
      await open(tester, _game(rolls: 10), look: look);
      expect(tester.getCenter(roll).dx, closeTo(look.size.width / 2, .5));
      // Five to a row.
      expect(tester.getSize(find.byType(RollDots)), const Size(70, 25));
    });
  }

  testWidgets('a re-roll takes two taps', (tester) async {
    await open(tester, _game());
    expect(find.byType(RerollButton), findsNothing);
    await rollIt(tester, [1, 1]);
    fakes.moves.dice.add([5, 5]);
    await tester.tap(find.byType(RerollButton));
    await tester.pump();
    await tester.tap(find.byType(RerollButton));
    await tester.pump();
    await tester.pump();
    expect(find.text("Your 2 is gone. Here's the new roll!"), findsOneWidget);
    await land(tester);
    expect(find.text('You scored 10'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
  });

  testWidgets('scores follow the game', (tester) async {
    await open(tester, _game());
    await rollIt(tester, [3, 4]);
    await tester.tap(find.bySemanticsLabel('Scores'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Ali (you)'), findsOneWidget);
    expect(find.text('Setting the target · 2 rolls left'), findsNWidgets(2));
    expect(find.text('waiting'), findsOneWidget);
  });

  testWidgets('the rules are there in the middle of a game', (tester) async {
    await open(tester, _game());
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('How to play'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('A double six rolls again'), findsOneWidget);
  });

  testWidgets('leaving asks first', (tester) async {
    final app = await open(tester, _game());
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Leave game'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Leaving now is a forfeit: Sara wins.'), findsOneWidget);
    await tester.tap(find.text('Forfeit'));
    await tester.pump();
    await tester.tap(find.text('Tap again to forfeit'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(fakes.rooms.asked, contains('forfeit'));
    expect(app.path, ['/']);
    await tester.pump(const Duration(seconds: 20));
  });
}
