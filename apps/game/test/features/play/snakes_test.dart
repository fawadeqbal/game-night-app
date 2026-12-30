import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _sara = Account(id: 'sara', isGuest: false, chosenName: 'Sara');
const _omar = RoomPlayer(userId: 'omar', name: 'Omar', seat: 2);

/// Snakes night, with everyone on the square given for them.
RoomSnapshot _game({
  List<int> squares = const [0, 0],
  int turn = 0,
  SnakesLevel level = SnakesLevel.medium,
}) => RoomSnapshot(
  room: sampleRoom(
    code: 'YDFRZ5',
    name: 'Snakes night',
    status: RoomStatus.playing,
    rules: GameRules.snakes(level: level),
  ).copyWith(round: 1, turnSeat: turn),
  players: [
    for (final (at, player) in const [aliInRoom, saraInRoom, _omar].indexed)
      if (at < squares.length)
        player.copyWith(
          score: squares[at],
          state: {'pos': squares[at], 'results': const <Object?>[]},
        ),
  ],
);

void main() {
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.tiles.load();
  });

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<void> open(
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
    app.navigation.open('/room/ydfrz5');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    // The banner of the first turn.
    await tester.pump(const Duration(seconds: 2));
  }

  final die = find.byType(DieButton);
  String? line(WidgetTester tester) =>
      tester.widget<StatusPill>(find.byType(StatusPill)).text;

  Future<void> roll(WidgetTester tester, int face) async {
    fakes.moves.dice.add([face]);
    await tester.tap(die);
    await tester.pump();
    await tester.pump();
  }

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    for (var at = 0; at < milliseconds; at += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('your turn (${look.name})', (tester) async {
        await open(tester, _game(), look: look);
        await look.check(tester, 'snakes/board-your-turn', within: .14);
      });

      testWidgets('close to the end (${look.name})', (tester) async {
        fakes = FakeServices(account: _sara);
        await open(tester, _game(squares: [7, 98], turn: 1), look: look);
        await look.check(tester, 'snakes/close-to-finish', within: .14);
      });

      testWidgets('three in Urdu (${look.name})', (tester) async {
        await open(
          tester,
          _game(squares: [12, 34, 98], level: SnakesLevel.hard),
          look: look,
          locale: const Locale('ur'),
        );
        await roll(tester, 5);
        await wait(tester, 5000);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a ladder on the way up', (tester) async {
      await open(tester, _game(), isMoving: true);
      await roll(tester, 2);
      await wait(tester, 1900);
      await Look.base.check(tester, 'snakes/ladder-climb', within: .14);
      await wait(tester, 4000);
    });
  });

  testWidgets('up a ladder, step by step', (tester) async {
    await open(tester, _game(), isMoving: true);
    expect(line(tester), 'Your turn · tap the die to roll');
    await roll(tester, 2);
    expect(line(tester), 'Rolling…');
    await wait(tester, 1100);
    expect(line(tester), 'You rolled *2*');
    await wait(tester, 500);
    expect(line(tester), 'You climbed from *2* to *23*');
    expect(find.text('Ladder!'), findsOneWidget);
    // Nobody reads where it ends before it is there.
    expect(find.text('23'), findsNothing);
    await wait(tester, 2500);
    expect(find.text('23'), findsOneWidget);
    expect(line(tester), 'Sara is rolling');
    expect(tester.widget<DieButton>(die).onPressed, isNull);
  });

  testWidgets('down a snake', (tester) async {
    await open(tester, _game(squares: [12, 34]), isMoving: true);
    await roll(tester, 5);
    await wait(tester, 2300);
    expect(line(tester), 'You slid from *17* down to *7*');
    expect(find.text('Snake bite!'), findsOneWidget);
    await wait(tester, 2500);
    expect(find.text('Square 7'), findsOneWidget);
  });

  testWidgets('a six rolls again', (tester) async {
    await open(tester, _game(squares: [23, 0]), isMoving: true);
    await roll(tester, 6);
    await wait(tester, 2200);
    expect(line(tester), '*Six!* Roll again');
    await wait(tester, 1000);
    expect(tester.widget<DieButton>(die).onPressed, isNotNull);
  });

  testWidgets('too much to finish', (tester) async {
    await open(tester, _game(squares: [98, 0]), isMoving: true);
    await roll(tester, 5);
    await wait(tester, 1200);
    expect(line(tester), 'You rolled 5. You need exactly *2* to finish');
    await wait(tester, 2000);
    expect(find.text('98'), findsOneWidget);
  });

  testWidgets('with three the others race on', (tester) async {
    await open(tester, _game(squares: [98, 40, 50]), isMoving: true);
    await roll(tester, 2);
    await wait(tester, 1600);
    expect(line(tester), 'You finished 1st! The others race on');
    expect(find.text('You win!'), findsOneWidget);
    await wait(tester, 2500);
    expect(find.text('1st place'), findsOneWidget);
    expect(line(tester), 'Sara is rolling');
    unawaited(fakes.moves.theirRoll([3]));
    await wait(tester, 1500);
    expect(line(tester), 'Sara rolled *3*');
    await wait(tester, 3000);
  });

  group('whose turn it is shows on the die', () {
    Die lying(WidgetTester tester) =>
        tester.widget(find.descendant(of: die, matching: find.byType(Die)));
    final sara = PlayerAvatar.seatColor(1);

    testWidgets('in the colour of their pawn', (tester) async {
      await open(tester, _game(), isMoving: true);
      expect(lying(tester).tint, PlayerAvatar.seatColor(0));
      await roll(tester, 3);
      await wait(tester, 1500);
      // Still mine while my pawn walks.
      expect(lying(tester).tint, PlayerAvatar.seatColor(0));
      await wait(tester, 2500);
      expect(line(tester), 'Sara is rolling');
      expect(lying(tester).tint, sara);
      expect(TurnTint.of(tester.element(die))!.color, sara);
    });

    testWidgets('and in the look they own', (tester) async {
      fakes.profile.look = const PlayerLook(userId: 'sara', dice: 'ruby');
      await open(tester, _game(), isMoving: true);
      expect(lying(tester).skin, DiceSkin.classic);
      await roll(tester, 3);
      await wait(tester, 4000);
      expect(line(tester), 'Sara is rolling');
      expect(lying(tester).skin, DiceSkin.ruby);
      expect(lying(tester).value, 3);
    });
  });

  testWidgets('under the board rolls too', (tester) async {
    await open(tester, _game());
    fakes.moves.dice.add([1]);
    await tester.tapAt(tester.getTopLeft(die) + const Offset(46, 6));
    await tester.pump();
    expect(fakes.moves.seen, hasLength(1));
    await wait(tester, 5000);
  });

  testWidgets('says where everyone is', (tester) async {
    await open(tester, _game(squares: [12, 34]));
    expect(
      find.bySemanticsLabel(RegExp('You: Square 12, Sara: Square 34')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Roll the die'), findsOneWidget);
  });
}
