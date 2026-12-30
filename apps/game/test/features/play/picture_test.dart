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

  Future<void> turnWheel(WidgetTester tester, double by) async {
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(CarromFineWheel)),
    );
    await finger.moveBy(Offset(0, by));
    await finger.up();
    await tester.pump();
  }

  testWidgets('picture', (tester) async {
    await open(tester, _game(pieces: const [
      (id: 0, x: 507.5, y: 524.8),
      (id: 1, x: 325.8, y: 84.0),
      (id: 3, x: 91.6, y: 173.9),
      (id: 5, x: 129.1, y: 284.9),
      (id: 8, x: 507.5, y: 463.3),
      (id: 10, x: 945.9, y: 421.3),
      (id: 12, x: 932.4, y: 547.2),
      (id: 13, x: 168.2, y: 757.1),
      (id: 15, x: 512.0, y: 731.7),
      (id: 17, x: 501.5, y: 857.6),
      (id: 2, x: 942.9, y: 119.9),
      (id: 4, x: 430.9, y: 503.8),
      (id: 6, x: 560.1, y: 481.3),
      (id: 7, x: 627.6, y: 727.2),
      (id: 9, x: 527.0, y: 793.1),
      (id: 11, x: 219.2, y: 815.6),
    ]));
    await tester.tapAt(at(tester, 395, 860));
    await tester.pump();
    await tester.tapAt(at(tester, 275, 964));
    await tester.pump();
    await expectLater(find.byType(ScreenShot), matchesGoldenFile('goldens/pic_stop.png'));
  });
}
