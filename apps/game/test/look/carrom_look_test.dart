import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';

import '../support/fake_services.dart';
import '../support/looks.dart';
import '../support/pump_app.dart';
import '../support/samples.dart';
import '../support/saved_games.dart';

const _engine = CarromEngine();
const _sara = Account(id: 'sara', isGuest: false, chosenName: 'Sara');
const _pieces = <CarromPiece>[
  (id: 0, x: 500, y: 500),
  (id: 1, x: 620, y: 330),
  (id: 2, x: 300, y: 420),
  (id: 3, x: 440, y: 250),
  (id: 4, x: 700, y: 560),
  (id: 5, x: 150, y: 300),
  (id: 6, x: 560, y: 640),
  (id: 7, x: 860, y: 150),
  (id: 8, x: 200, y: 640),
];

/// The board of his three pictures.
const _his = <CarromPiece>[
  (id: 0, x: 313, y: 484),
  (id: 1, x: 267, y: 406),
  (id: 3, x: 147, y: 499),
  (id: 2, x: 57, y: 714),
  (id: 4, x: 439, y: 201),
  (id: 6, x: 69, y: 251),
  (id: 7, x: 197, y: 533),
  (id: 9, x: 235, y: 575),
  (id: 11, x: 679, y: 765),
  (id: 14, x: 743, y: 847),
  (id: 16, x: 291, y: 940),
];

RoomSnapshot _game(List<CarromPiece>? pieces) {
  const rules = CarromRules();
  final start = _engine.start(rules, 2);
  final state = pieces == null
      ? start
      : CarromState(
          rules: rules,
          game: start.game.copyWith(
            hasBroken: true,
            pieces: [for (final piece in pieces) piece.id]..sort(),
          ),
          pieces: pieces,
          seats: start.seats,
          turn: 0,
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
      players: const [aliInRoom, saraInRoom],
    ),
  );
}

void main() {
  const out = String.fromEnvironment('OUT', defaultValue: '/tmp/shots');
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.carrom.load();
    await loadAllLookArt();
  });
  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var at = 0; at < ms; at += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Offset at(WidgetTester tester, double x, double y) {
    final box = tester.getRect(find.byType(CarromBoardView));
    return box.topLeft + Offset(x + 58, y + 58) * (box.width / 1116);
  }

  Future<void> aim(WidgetTester t, double from, double x, double y) async {
    await t.tapAt(at(t, from, 860));
    await t.pump();
    await t.tapAt(at(t, x, y));
    await t.pump();
  }

  /// Lets the board be baked into its picture first, as on a phone.
  Future<void> save(WidgetTester tester, String name) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await shoot(tester, '$out/$name.png');
  }

  Future<void> open(
    WidgetTester tester,
    List<CarromPiece>? pieces, {
    Look look = Look.base,
  }) async {
    fakes.progress.kept.value ??= sampleProgress(coins: 12480, gems: 36);
    fakes.rooms.current = _game(pieces);
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    app.navigation.open('/room/pgxhzk');
    await tester.pump(const Duration(milliseconds: 100));
    await wait(tester, 2000);
  }

  testWidgets('break', (tester) async {
    await open(tester, null);
    await save(tester, 'break');
  });
  for (final (name, x, y, size) in [
    ('his1', 103.0, 749.0, const Size(393, 873)),
    ('his2', 495.0, 223.0, const Size(393, 873)),
    ('his3', 772.0, 32.0, const Size(393, 873)),
    ('his1_small', 103.0, 749.0, const Size(360, 640)),
    ('his3_wide', 772.0, 32.0, const Size(800, 1100)),
  ]) {
    testWidgets(name, (tester) async {
      fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
      fakes.rooms.current = _game(_his);
      Look.base.wear(tester, fakes);
      usePhone(tester, size);
      final app = await pumpApp(tester, fakes);
      app.navigation.open('/room/pgxhzk');
      await tester.pump(const Duration(milliseconds: 100));
      await wait(tester, 2000);
      await aim(tester, 581, x, y);
      if (name == 'his2') {
        final bar = tester.getRect(find.byType(CarromPowerBar));
        final finger = await tester.startGesture(
          bar.topCenter + const Offset(0, 20),
        );
        await finger.moveBy(Offset(0, bar.height * .5));
        await tester.pump();
        await save(tester, name);
        await finger.cancel();
        await tester.pump();
        return;
      }
      await save(tester, name);
    });
  }
  for (final (name, size, path) in [
    ('side_game', const Size(873, 393), '/room/pgxhzk'),
    ('side_small', const Size(640, 360), '/room/pgxhzk'),
    ('side_theirs', const Size(844, 390), '/room/pgxhzk'),
    ('side_training', const Size(873, 393), '/training/carrom-2-04'),
    ('side_daily', const Size(740, 360), '/shot/play'),
    ('side_over', const Size(740, 360), '/training/carrom-1-01'),
    ('side_replay', const Size(844, 390), '/replay/a-game'),
  ]) {
    testWidgets(name, (tester) async {
      if (name == 'side_theirs') fakes = FakeServices(account: _sara);
      fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
      final training = Training(
        stars: {for (final lesson in CarromLessons.all) lesson.id: 3},
        prizes: const [100, 200, 300],
      );
      fakes.training.kept
        ..value = training
        ..answer = Ok(training);
      fakes.dailyShot.kept.value = sampleDaily();
      fakes.dailyShot.keptBoard.value = sampleDailyBoard;
      if (path.startsWith('/room')) {
        fakes.rooms.current = _game(_his);
      }
      fakes.history.record = webGame(GameKind.carrom);
      Look.base.wear(tester, fakes);
      usePhone(tester, size);
      tester.view.padding = const FakeViewPadding(left: 30, top: 24, bottom: 16);
      final app = await pumpApp(tester, fakes);
      app.navigation.open(path);
      await wait(tester, 2400);
      if (name == 'side_over') {
        final shot = CarromLessons.byId('carrom-1-01')!.answer.single;
        await aim(
          tester,
          shot.x,
          shot.x + shot.vx / shot.speed * 300,
          shot.y + shot.vy / shot.speed * 300,
        );
        tester.widget<CarromPowerBar>(find.byType(CarromPowerBar)).onRelease!(
          shot.speed / CarromShot.fastest,
        );
        await wait(tester, 9000);
      } else if (name != 'side_theirs' && name != 'side_replay') {
        await aim(tester, 581, 495, 223);
      }
      await save(tester, name);
      await wait(tester, 5000);
    });
  }
  testWidgets('bank', (tester) async {
    await open(tester, _pieces);
    await aim(tester, 380, 800, 636);
    await save(tester, 'bank');
  });
  testWidgets('bank up', (tester) async {
    await open(tester, _pieces, look: Look.dark);
    await aim(tester, 380, 372, 100);
    await save(tester, 'bank_up');
  });
  testWidgets('bank small', (tester) async {
    await open(tester, _pieces, look: Look.small);
    await aim(tester, 640, 60, 470);
    await save(tester, 'bank_small');
  });
  testWidgets('cut large', (tester) async {
    await open(tester, _pieces, look: Look.large);
    await aim(tester, 263, 175, 330);
    await save(tester, 'cut_large');
  });
  testWidgets('pocket', (tester) async {
    await open(tester, _pieces);
    await aim(tester, 440, 45, 55);
    await save(tester, 'pocket');
  });
  testWidgets('foul', (tester) async {
    await open(tester, [..._pieces, (id: 9, x: 760, y: 846)]);
    await aim(tester, 380, 900, 855);
    await save(tester, 'foul');
  });
  testWidgets('theirs', (tester) async {
    fakes = FakeServices(account: _sara);
    await open(tester, _pieces);
    fakes.room.tell(
      const RoomUpdate.signalled(
        RoomSignal.aim({
          'seat': 0,
          'x': 380.0,
          'y': 860.0,
          'dx': .88,
          'dy': -.475,
          'p': .5,
        }),
      ),
    );
    await wait(tester, 400);
    await save(tester, 'theirs');
  });
  for (final id in ['onyx', 'mughal', 'truck']) {
    testWidgets(id, (tester) async {
      fakes.progress.kept.value = sampleProgress(coins: 3480000, gems: 36)
          .copyWith(
            equipped: {'dice': id, 'theme': id},
            owned: {'dice:$id', 'theme:$id'},
          );
      await open(tester, _pieces);
      await aim(tester, 380, 800, 636);
      await save(tester, id);
    });
  }
  for (final (name, id) in [
    ('training2', 'carrom-2-04'),
    ('training3', 'carrom-3-02'),
  ]) {
    testWidgets(name, (tester) async {
      fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
      final training = Training(
        stars: {for (final lesson in CarromLessons.all) lesson.id: 3},
        prizes: const [100, 200, 300],
      );
      fakes.training.kept
        ..value = training
        ..answer = Ok(training);
      Look.base.wear(tester, fakes);
      final app = await pumpApp(tester, fakes);
      await app.open('/training/$id');
      await aim(tester, 272, 60, 440);
      await save(tester, name);
    });
  }
  testWidgets('daily', (tester) async {
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    fakes.dailyShot.kept.value = sampleDaily();
    fakes.dailyShot.keptBoard.value = sampleDailyBoard;
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open('/shot');
    await save(tester, 'daily');
    await app.open('/shot/play');
    await aim(tester, 500, 940, 420);
    await save(tester, 'daily_play');
  });
}
