import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/play/carrom/carrom_aim.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _engine = CarromEngine();
const _sara = Account(id: 'sara', isGuest: false, chosenName: 'Sara');
final _white = CarromColor.white.pieces;

/// Carrom night, where Ali breaks and plays white.
RoomSnapshot _game({
  CarromRules rules = const CarromRules(),
  List<CarromPiece>? pieces,
  int queenOf = CarromGame.none,
  int players = 2,
  int turn = 0,
}) {
  final start = _engine.start(rules, players);
  final state = pieces == null
      ? start
      : CarromState(
          rules: rules,
          game: start.game.copyWith(
            hasBroken: true,
            pieces: [for (final piece in pieces) piece.id]..sort(),
            queenOf: queenOf,
          ),
          pieces: pieces,
          seats: start.seats,
          turn: turn,
        );
  return _engine.write(
    state,
    RoomSnapshot(
      room: sampleRoom(
        code: 'PGXHZK',
        name: 'Carrom night',
        status: RoomStatus.playing,
        rules: rules,
      ).copyWith(round: 1),
      players: [
        aliInRoom,
        saraInRoom,
        if (players == 4) ...const [
          RoomPlayer(userId: 'omar', name: 'Omar', seat: 2),
          RoomPlayer(userId: 'zoya', name: 'Zoya', seat: 3),
        ],
      ],
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.carrom.load();
  });

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    for (var at = 0; at < milliseconds; at += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester,
    RoomSnapshot room, {
    Look look = Look.base,
    Locale locale = const Locale('en'),
  }) async {
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    fakes.rooms.current = room;
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    app.navigation.open('/room/pgxhzk');
    await tester.pump(const Duration(milliseconds: 100));
    await wait(tester, 2000);
  }

  final board = find.byType(CarromBoardView);
  CarromBoardView view(WidgetTester tester) => tester.widget(board);
  String? line(WidgetTester tester) =>
      tester.widget<StatusPill>(find.byType(StatusPill)).text;

  /// A place on the board, as whoever holds the phone sees it.
  Offset at(WidgetTester tester, double x, double y) {
    final box = tester.getRect(board);
    return box.topLeft + Offset(x + 58, y + 58) * (box.width / 1116);
  }

  /// Pulls the power bar down and lets go.
  Future<void> shoot(WidgetTester tester, double power) async {
    final bar = tester.getRect(find.byType(CarromPowerBar));
    final finger = await tester.startGesture(
      bar.topCenter + const Offset(0, 9),
    );
    await finger.moveBy(Offset(0, bar.height * .9 * power));
    await tester.pump();
    await finger.up();
    await tester.pump();
  }

  void expectWheelLeftPowerRight(WidgetTester tester) {
    final wood = tester.getRect(board);
    final wheel = tester.getCenter(find.byType(CarromFineWheel));
    final power = tester.getCenter(find.byType(CarromPowerBar));
    expect(wheel.dx, lessThan(wood.left));
    expect(power.dx, greaterThan(wood.right));
  }

  Future<void> turnWheel(WidgetTester tester, double by) async {
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(CarromFineWheel)),
    );
    await finger.moveBy(Offset(0, by));
    await finger.up();
    await tester.pump();
  }

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('your break (${look.name})', (tester) async {
        await open(tester, _game(), look: look);
        await look.checkOwn('your_turn');
      });

      testWidgets('their turn (${look.name})', (tester) async {
        fakes = FakeServices(account: _sara);
        await open(tester, _game(), look: look);
        await look.checkOwn('their_turn');
      });

      testWidgets('pulling the power bar (${look.name})', (tester) async {
        await open(tester, _game(), look: look);
        await tester.tapAt(at(tester, 452, 860));
        await tester.pump();
        await tester.tapAt(at(tester, 448, 440));
        await tester.pump();
        final bar = tester.getRect(find.byType(CarromPowerBar));
        final finger = await tester.startGesture(
          bar.topCenter + const Offset(0, 20),
        );
        await finger.moveBy(Offset(0, bar.height * .8));
        await tester.pump();
        await look.checkOwn('power');
        await finger.cancel();
        await tester.pump();
      });

      testWidgets('nothing lies over the board (${look.name})', (tester) async {
        await open(tester, _game(), look: look);
        final wood = tester.getRect(board);
        Rect seen(Type control) {
          final box = tester.getRect(find.byType(control));
          return Rect.fromCenter(
            center: box.center,
            width: carromControl,
            height: box.height,
          );
        }

        final wheel = seen(CarromFineWheel);
        final power = seen(CarromPowerBar);
        expect(wheel.left, greaterThanOrEqualTo(0));
        expect(
          wheel.right,
          lessThanOrEqualTo(wood.left - carromControlGap + 1),
        );
        expect(
          power.left,
          greaterThanOrEqualTo(wood.right + carromControlGap - 1),
        );
        expect(power.right, lessThanOrEqualTo(look.size.width));
        // A finger on them doesn't reach the bed either.
        final frame = wood.width * 58 / 1116;
        expect(
          tester.getRect(find.byType(CarromFineWheel)).right,
          lessThan(wood.left + frame),
        );
        expect(
          tester.getRect(find.byType(CarromPowerBar)).left,
          greaterThan(wood.right - frame),
        );
      });

      testWidgets('in Urdu (${look.name})', (tester) async {
        await open(tester, _game(), look: look, locale: const Locale('ur'));
        expect(tester.takeException(), isNull);
        expectWheelLeftPowerRight(tester);
      });
    }
  });

  group('held sideways', () {
    for (final (name, size) in const [
      ('usual', Size(873, 393)),
      ('small', Size(640, 360)),
      ('old', Size(667, 375)),
    ]) {
      testWidgets('all of it fits ($name)', (tester) async {
        fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
        fakes.rooms.current = _game();
        usePhone(tester, size);
        tester.view.padding = const FakeViewPadding(
          left: 30,
          top: 24,
          bottom: 16,
        );
        final app = await pumpApp(tester, fakes);
        app.navigation.open('/room/pgxhzk');
        await wait(tester, 2100);
        expect(tester.takeException(), isNull);
        expectWheelLeftPowerRight(tester);
        final wood = tester.getRect(board);
        // The board has nearly all of the height, or what the width leaves.
        expect(wood.height, greaterThan(size.height * .55));
        final screen = Offset.zero & size;
        for (final part in [
          wood,
          tester.getRect(find.byType(CarromPowerBar)),
          tester.getRect(find.byType(CarromFineWheel)),
          tester.getRect(find.byType(CarromRail)),
          tester.getRect(find.byType(StatusPill)),
          tester.getRect(find.byType(PlayerStrip)),
        ]) {
          expect(screen.expandToInclude(part), screen);
        }
        for (final beside in [CarromRail, StatusPill, PlayerStrip]) {
          expect(
            tester.getRect(find.byType(beside)).overlaps(wood),
            isFalse,
            reason: '$beside',
          );
          for (final control in [CarromFineWheel, CarromPowerBar]) {
            expect(
              tester
                  .getRect(find.byType(control))
                  .overlaps(tester.getRect(find.byType(beside))),
              isFalse,
              reason: '$control and $beside',
            );
          }
        }
        // It plays as upright.
        await tester.tapAt(at(tester, 380, 860));
        await tester.pump();
        expect(view(tester).pose!.x, 380);
        final rail = tester.getRect(find.byType(CarromRail));
        await tester.tapAt(rail.centerRight - const Offset(18, 0));
        await tester.pump();
        expect(view(tester).pose!.x, 800);
        await shoot(tester, .9);
        expect(view(tester).showing, isNotNull);
        await wait(tester, 9000);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('turning the phone keeps the aim', (tester) async {
      await open(tester, _game());
      await tester.tapAt(at(tester, 380, 860));
      await tester.pump();
      tester.view.physicalSize = const Size(844, 390);
      await wait(tester, 200);
      expect(tester.takeException(), isNull);
      expect(view(tester).pose!.x, 380);
      tester.view.physicalSize = const Size(390, 844);
      await wait(tester, 200);
      expect(view(tester).pose!.x, 380);
    });

    testWidgets('four players', (tester) async {
      fakes.rooms.current = _game(
        rules: const CarromRules(players: 4),
        players: 4,
        turn: 2,
        pieces: CarromBoard.rack,
      );
      usePhone(tester, const Size(740, 360));
      final app = await pumpApp(tester, fakes);
      app.navigation.open('/room/pgxhzk');
      await wait(tester, 2100);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a shot runs at once, and only once', (tester) async {
    fakes.moves.wait = Completer();
    await open(tester, _game());
    await shoot(tester, .9);
    final film = view(tester).showing!.film;
    expect(film.event.stroke.shot!.speed, closeTo(2340, 40));
    fakes.moves.wait!.complete();
    await wait(tester, 500);
    expect(view(tester).showing?.film, same(film));
    expect(fakes.moves.seen, [0]);
    await wait(tester, 9000);
    expect(view(tester).showing, isNull);
    expect(
      view(tester).pieces.map((piece) => piece.id),
      film.event.stroke.board.map((piece) => piece.id),
    );
  });

  testWidgets('a little pull is no shot', (tester) async {
    await open(tester, _game());
    await shoot(tester, .02);
    expect(fakes.moves.seen, isEmpty);
    expect(line(tester), 'Pull the power bar further down to shoot');
  });

  testWidgets('a finger places the striker and points the line', (
    tester,
  ) async {
    await open(tester, _game());
    await tester.tapAt(at(tester, 380, 860));
    await tester.pump();
    expect(view(tester).pose!.x, 380);
    await tester.tapAt(at(tester, 380, 300));
    await tester.pump();
    expect(view(tester).pose!.dx, closeTo(0, .01));
    await tester.tapAt(at(tester, 900, 950));
    await tester.pump();
    // Never back toward the shooter: the line stops at their baseline.
    expect(view(tester).pose!.dx, greaterThan(.9));
    expect(view(tester).pose!.dy, closeTo(-.06, .001));
    await turnWheel(tester, 40);
    expect(view(tester).pose!.dy, closeTo(-.06, .001));
    await tester.tapAt(at(tester, 100, 950));
    await tester.pump();
    expect(view(tester).pose!.dx, lessThan(-.9));
    expect(view(tester).pose!.dy, closeTo(-.06, .001));
    await turnWheel(tester, -40);
    expect(view(tester).pose!.dy, closeTo(-.06, .001));
    await turnWheel(tester, 40);
    expect(view(tester).pose!.dy, lessThan(-.1));

    final rail = tester.getRect(find.byType(CarromRail));
    await tester.tapAt(rail.centerRight - const Offset(18, 0));
    await tester.pump();
    expect(view(tester).pose!.x, 800);

    final before = view(tester).pose!.dx;
    await turnWheel(tester, -30);
    expect((view(tester).pose!.dx - before).abs(), inInclusiveRange(.0001, .1));
  });

  testWidgets('a piece under the striker stops the shot', (tester) async {
    await open(
      tester,
      _game(
        pieces: [
          (id: _white[0], x: 700, y: 850),
          (id: _white[1], x: 300, y: 300),
          (id: 2, x: 500, y: 300),
          (id: 4, x: 600, y: 300),
          (id: 0, x: 500, y: 500),
        ],
      ),
    );
    await tester.tapAt(at(tester, 900, 855));
    await tester.pump();
    expect(line(tester), startsWith('*Your turn*'));

    await tester.tapAt(at(tester, 690, 860));
    await tester.pump();
    await shoot(tester, .5);
    expect(line(tester), 'Move the striker off the piece first');
    expect(fakes.moves.seen, isEmpty);
  });

  testWidgets('says what a shot came to', (tester) async {
    // One white piece at the pocket, straight up from the striker.
    await open(
      tester,
      _game(
        rules: const CarromRules(target: 12),
        queenOf: 0,
        pieces: [
          (id: _white[0], x: 90, y: 90),
          (id: 2, x: 700, y: 300),
          (id: 4, x: 800, y: 300),
        ],
      ),
    );
    await tester.tapAt(at(tester, 263, 860));
    await tester.pump();
    await tester.tapAt(at(tester, 112, 145));
    await tester.pump();
    await shoot(tester, .6);
    await wait(tester, 3500);
    expect(find.text('You win the board!'), findsOneWidget);
    expect(find.text('+5'), findsOneWidget);
    expect(
      find.text('2 pieces left on the board + 3 for the queen'),
      findsOneWidget,
    );
    await wait(tester, 3000);
    expect(find.text('Board 2'), findsWidgets);
    expect(view(tester).pieces, hasLength(19));
    await wait(tester, 2000);
  });

  testWidgets('warns before the last piece, which loses the board', (
    tester,
  ) async {
    // One white piece at the pocket, and the queen still in the middle.
    await open(
      tester,
      _game(
        rules: const CarromRules(target: 12),
        pieces: [
          (id: 0, x: 500, y: 500),
          (id: _white[0], x: 90, y: 90),
          (id: 2, x: 700, y: 300),
          (id: 4, x: 800, y: 300),
        ],
      ),
    );
    expect(line(tester), startsWith('*Queen first*'));
    await tester.tapAt(at(tester, 263, 860));
    await tester.pump();
    await tester.tapAt(at(tester, 112, 145));
    await tester.pump();
    await shoot(tester, .6);
    await wait(tester, 3500);
    expect(find.text('+3'), findsOneWidget);
    expect(
      find.text('The last piece went in before the queen'),
      findsOneWidget,
    );
    await wait(tester, 5000);
  });

  testWidgets('shows how the other player aims and shoots', (tester) async {
    fakes = FakeServices(account: _sara);
    await open(tester, _game());
    expect(view(tester).pose!.dy, 0);
    fakes.room.tell(
      const RoomUpdate.signalled(
        RoomSignal.aim({
          'seat': 0,
          'x': 380.0,
          'y': 860.0,
          'dx': 0.0,
          'dy': -1.0,
          'p': .5,
        }),
      ),
    );
    await wait(tester, 300);
    expect(view(tester).pose, (
      x: 380.0,
      y: 860.0,
      dx: 0.0,
      dy: -1.0,
      power: .5,
    ));
    expect(view(tester).side, 2);

    final state = _engine.read(fakes.rooms.current!);
    await fakes.moves.theirStroke(
      _engine.strokeOf(
        state,
        const CarromShot(x: 380, y: 860, vx: 0, vy: -900),
      ),
    );
    await tester.pump();
    expect(view(tester).showing, isNotNull);
    await wait(tester, 5000);
    expect(view(tester).showing, isNull);
    await wait(tester, 2000);
  });

  testWidgets('tells the others how you aim', (tester) async {
    await open(tester, _game());
    await tester.tapAt(at(tester, 380, 860));
    await wait(tester, 300);
    final aims = fakes.room.sent.whereType<AimSignal>();
    expect(aims.last.aim['x'], 380);
    expect(CarromAimSignal.read(aims.last.aim, seat: 0, side: 0)!.x, 380);
  });

  testWidgets('a shot that was refused goes back', (tester) async {
    await open(tester, _game());
    fakes.moves.failure = const NetworkFailure();
    await shoot(tester, .8);
    await wait(tester, 300);
    expect(view(tester).showing, isNull);
    expect(view(tester).pieces, hasLength(19));
    fakes.moves
      ..failure = null
      ..strokes.clear();
    await shoot(tester, .8);
    await wait(tester, 300);
    expect(view(tester).showing, isNotNull);
    await wait(tester, 9000);
  });

  testWidgets('partners play together', (tester) async {
    await open(
      tester,
      _game(
        rules: const CarromRules(players: 4),
        players: 4,
        turn: 2,
        pieces: CarromBoard.rack,
      ),
    );
    expect(find.text('Your partner, Omar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a screen reader can play it', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, _game());
    expect(
      find.bySemanticsLabel(
        'Carrom board. White 9, black 9, queen on the board',
      ),
      findsOneWidget,
    );
    final power = find.semantics.byLabel('Power');
    for (var i = 0; i < 6; i++) {
      tester.semantics.increase(power);
      await tester.pump();
    }
    tester.semantics.customAction(
      power,
      const CustomSemanticsAction(label: 'Shoot'),
    );
    await wait(tester, 300);
    expect(fakes.moves.seen, hasLength(1));
    await wait(tester, 9000);
    handle.dispose();
  });
}
