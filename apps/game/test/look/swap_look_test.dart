import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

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
  (id: 9, x: 150, y: 300),
  (id: 11, x: 560, y: 640),
  (id: 14, x: 860, y: 150),
  (id: 16, x: 200, y: 640),
];

RoomSnapshot _game() {
  const rules = CarromRules(timer: 15);
  final start = _engine.start(rules, 2);
  return _engine.write(
    CarromState(
      rules: rules,
      game: start.game.copyWith(
        hasBroken: true,
        pieces: [for (final piece in _pieces) piece.id]..sort(),
      ),
      pieces: _pieces,
      seats: start.seats,
      turn: 0,
    ),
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

const _up = Size(393, 873);
const _side = Size(873, 393);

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

  for (final (name, size, path, locale) in [
    ('up_play', _up, '/room/pgxhzk', 'en'),
    ('up_ur', _up, '/room/pgxhzk', 'ur'),
    ('up_small', const Size(360, 640), '/room/pgxhzk', 'en'),
    ('up_tiny', const Size(320, 568), '/room/pgxhzk', 'en'),
    ('up_tablet', const Size(800, 1100), '/room/pgxhzk', 'en'),
    ('up_theirs', _up, '/room/pgxhzk', 'en'),
    ('up_cpu', _up, '/cpu/carrom', 'en'),
    ('up_shared', _up, '/offline/carrom', 'en'),
    ('up_training', _up, '/training/carrom-2-04', 'en'),
    ('up_daily', _up, '/shot/play', 'en'),
    ('up_answer', _up, '/shot/answer', 'en'),
    ('up_replay', _up, '/replay/a-game', 'en'),
    ('side_play', _side, '/room/pgxhzk', 'en'),
    ('side_ur', _side, '/room/pgxhzk', 'ur'),
    ('side_small', const Size(640, 360), '/room/pgxhzk', 'en'),
    ('side_theirs', const Size(844, 390), '/room/pgxhzk', 'en'),
    ('side_training', _side, '/training/carrom-2-04', 'en'),
    ('side_daily', const Size(740, 360), '/shot/play', 'en'),
    ('side_answer', const Size(740, 360), '/shot/answer', 'en'),
    ('side_replay', const Size(844, 390), '/replay/a-game', 'en'),
  ]) {
    testWidgets(name, (tester) async {
      final isTheirs = name.endsWith('theirs');
      if (isTheirs) fakes = FakeServices(account: _sara);
      fakes.settings.values['training_offered_ali'] = 'yes';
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
        final room = _game();
        fakes.rooms.current = room.copyWith(
          room: room.room.copyWith(
            turnDeadline: fakes.clock.now().add(const Duration(seconds: 13)),
          ),
        );
      }
      fakes.history.record = webGame(GameKind.carrom);
      Look.base.wear(tester, fakes);
      usePhone(tester, size);
      tester.view.padding = name.startsWith('side')
          ? const FakeViewPadding(left: 30, top: 24, bottom: 16)
          : const FakeViewPadding(top: 24);
      final app = await pumpApp(tester, fakes, locale: Locale(locale));
      app.navigation.open(path);
      await wait(tester, 2400);
      if (path.startsWith('/cpu') || path.startsWith('/offline')) {
        await tester.tap(find.byType(DockButton).last);
        await wait(tester, 3500);
      }
      TestGesture? finger;
      if (isTheirs) {
        fakes.room.tell(
          const RoomUpdate.signalled(
            RoomSignal.aim({
              'seat': 0,
              'x': 380.0,
              'y': 860.0,
              'dx': .5,
              'dy': -.866,
              'p': .5,
            }),
          ),
        );
        await wait(tester, 400);
      } else if (!path.startsWith('/replay')) {
        final box = tester.getRect(find.byType(CarromBoardView));
        Offset at(double x, double y) =>
            box.topLeft + Offset(x + 58, y + 58) * (box.width / 1116);
        await tester.tapAt(at(400, 860));
        await tester.pump();
        await tester.tapAt(at(495, 223));
        await tester.pump();
        final bar = tester.getRect(find.byType(CarromPowerBar));
        finger = await tester.startGesture(
          bar.topCenter + const Offset(0, 20),
        );
        await finger.moveBy(Offset(0, bar.height * .5));
        await tester.pump();
      } else {
        await wait(tester, 1200);
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await shoot(tester, '$out/$name.png');

      // Where everything is, and what lies over what.
      final parts = <String, Rect>{
        for (final type in const [
          CarromFineWheel,
          CarromPowerBar,
          CarromBoardView,
          CarromRail,
          StatusPill,
          TurnClockEdge,
          SeatRing,
          SeatMark,
          PlayerStrip,
          GameHud,
          RoomStrip,
          BarFigure,
          GameBarButton,
        ])
          for (final (n, one) in find.byType(type).evaluate().indexed)
            '$type$n': tester.getRect(find.byWidget(one.widget).first),
      };
      final text = StringBuffer('== $name\n');
      for (final MapEntry(:key, :value) in parts.entries) {
        text.writeln('$key $value');
      }
      for (final control in ['CarromFineWheel0', 'CarromPowerBar0']) {
        final box = parts[control];
        if (box == null) {
          text.writeln('MISSING $control');
          continue;
        }
        for (final MapEntry(:key, :value) in parts.entries) {
          if (key == control || key.startsWith('CarromBoardView')) continue;
          if (box.overlaps(value)) text.writeln('OVER $control $key');
        }
      }
      // The log is what comes back.
      // ignore: avoid_print
      print(text);
      await finger?.cancel();
      await tester.pump();
      await wait(tester, 5000);
      await tester.pumpWidget(const SizedBox());
      await wait(tester, 200);
    });
  }
}
