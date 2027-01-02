import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/play/archery/archery_board_area.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/archery_hand.dart';
import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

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
    bool hasPictures = false,
  }) async {
    fakes.rooms.current = room;
    look.wear(tester, fakes);
    if (hasPictures) {
      final isFar = (room.room.rules as ArcheryRules).isFar;
      await tester.runAsync(() => ArcheryPictures.load(isFar: isFar));
    }
    final app = await pumpApp(tester, fakes, locale: locale);
    app.navigation.open('/room/${room.room.code}');
    await wait(tester, 3000);
    if (hasPictures) {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
  }

  String? line(WidgetTester tester) =>
      tester.widget<StatusPill>(find.byType(StatusPill)).text;
  String hint(WidgetTester tester) =>
      tester.widget<HintPill>(find.byType(HintPill)).title;

  /// The app is put away, or the range would move on for ever.
  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('your first arrow (${look.name})', (tester) async {
        await open(tester, archeryMatch(), look: look, hasPictures: true);
        expect(hint(tester), 'Drag to aim');
        expect(find.text('15 m'), findsWidgets);
        await look.checkOwn('archery-start');
        await leave(tester);
      });

      testWidgets('in Urdu (${look.name})', (tester) async {
        await open(
          tester,
          archeryAfter([(20, 10)], rules: const ArcheryRules(isFar: true)),
          look: look,
          locale: const Locale('ur'),
        );
        expect(tester.takeException(), isNull);
        await leave(tester);
      });
    }
  });

  testWidgets('a finger on the range aims, and the sight stays there', (
    tester,
  ) async {
    await open(tester, archeryMatch());
    final still = sceneOn(tester);
    expect([still.bow!.pull, still.isAiming, still.isStill], [0, true, true]);
    final range = tester.getCenter(find.byType(ArcheryBoardArea));
    await tester.dragFrom(range, const Offset(60, -30));
    await wait(tester, 200);
    final moved = sceneOn(tester);
    expect(moved.aim.dx, greaterThan(still.aim.dx));
    expect(moved.aim.dy, greaterThan(still.aim.dy));
    expect(moved.bow!.pull, 0);
    expect([moved.at, moved.turn], [still.at, still.turn]);

    await wait(tester, 2000);
    expect(sceneOn(tester).aim, moved.aim);
    expect(fakes.moves.seen, isEmpty);
    await leave(tester);
  });

  testWidgets('the wheels move the sight a little', (tester) async {
    await open(tester, archeryMatch());
    final wheels = find.byType(CarromFineWheel);
    Offset aim() => sceneOn(tester).aim;
    final high = tester
        .getCenter(wheels.at(0))
        .dx
        .compareTo(tester.getCenter(wheels.at(1)).dx);
    expect(high, lessThan(0));

    var before = aim();
    await tester.dragFrom(tester.getCenter(wheels.at(0)), const Offset(0, -40));
    await wait(tester, 100);
    expect(aim().dx, before.dx);
    expect(aim().dy, greaterThan(before.dy));

    before = aim();
    await tester.dragFrom(tester.getCenter(wheels.at(1)), const Offset(40, 0));
    await wait(tester, 100);
    expect(aim().dx, greaterThan(before.dx));
    expect(aim().dy, before.dy);
    await leave(tester);
  });

  testWidgets('the bar draws the bow, and the arrow goes when it is let go', (
    tester,
  ) async {
    await open(tester, archeryMatch());
    final bar = await drawBow(tester);
    expect(sceneOn(tester).bow!.pull, 1);
    expect(hint(tester), 'Let go to shoot');

    // Another finger still aims.
    final before = sceneOn(tester).aim;
    final range = tester.getCenter(find.byType(ArcheryBoardArea));
    final aiming = await tester.startGesture(range, pointer: 9);
    await aiming.moveBy(const Offset(80, 0));
    await tester.pump(const Duration(milliseconds: 50));
    expect(sceneOn(tester).aim.dx, greaterThan(before.dx));
    await aiming.up();
    expect(fakes.moves.seen, isEmpty);

    await bar.up();
    await wait(tester, 300);
    expect(sceneOn(tester).flying, isNotNull);
    expect(hint(tester), 'Arrow away');
    final shot = ArcheryEvent.shotIn(fakes.rooms.current!.lastMove!.data)!;
    expect([shot.pull, shot.hands], [1000, ArcheryShot.calm]);

    await wait(tester, 1500);
    final points = fakes.rooms.current!.lastMove!.data['p'];
    expect(line(tester), points == 1 ? '1 point' : '$points points');
    await wait(tester, 3500);
    expect(hint(tester), "Sara's turn");
    expect(sceneOn(tester).stuck, hasLength(1));
    await leave(tester);
  });

  testWidgets('a quick pull shoots as soon as the string is back', (
    tester,
  ) async {
    await open(tester, archeryMatch());
    await tester.fling(find.byType(ArcheryDrawBar), const Offset(0, 220), 2000);
    await wait(tester, 800);
    expect(fakes.moves.seen, hasLength(1));
    await leave(tester);
  });

  testWidgets('a bar let go halfway shoots nothing and says why', (
    tester,
  ) async {
    await open(tester, archeryMatch());
    final finger = await drawBow(tester, far: 90);
    expect(sceneOn(tester).bow!.pull, inInclusiveRange(.3, .8));
    await finger.up();
    await wait(tester, 100);
    expect(fakes.moves.seen, isEmpty);
    expect(sceneOn(tester).bow!.pull, 0);
    expect(hint(tester), 'Drag to aim');
    expect(line(tester), 'Pull the bar all the way down, then let go');
    await leave(tester);
  });

  testWidgets('tired arms let the string down and nothing is lost', (
    tester,
  ) async {
    await open(tester, archeryMatch());
    final finger = await drawBow(tester);
    await wait(tester, 8400);
    expect(fakes.moves.seen, isEmpty);
    expect(line(tester), 'Your arms got tired. Pull the bar again');
    // The finger has to come off it first.
    await finger.moveBy(const Offset(0, 5));
    await wait(tester, 200);
    expect(sceneOn(tester).bow!.pull, 0);
    await finger.up();
    final again = await drawBow(tester);
    await again.up();
    await wait(tester, 200);
    expect(fakes.moves.seen, hasLength(1));
    await leave(tester);
  });

  testWidgets('the sight is where it was for the next arrow of a round', (
    tester,
  ) async {
    final room = archeryMatch();
    await open(tester, room);
    final range = tester.getCenter(find.byType(ArcheryBoardArea));
    await tester.dragFrom(range, const Offset(70, -40));
    await wait(tester, 100);
    final aim = sceneOn(tester).aim;
    final bar = await drawBow(tester);
    await bar.up();
    await wait(tester, 6000);
    await fakes.moves.theirArrow(shotAt(fakes.rooms.current!));
    await wait(tester, 6000);
    expect(hint(tester), 'Drag to aim');
    expect(sceneOn(tester).aim, aim);
    await leave(tester);
  });

  testWidgets('near targets show where the wind takes the arrow', (
    tester,
  ) async {
    await open(tester, archeryMatch());
    expect(sceneOn(tester).drift!.dx, greaterThan(0));
    expect(line(tester), 'Bring the end of the dots to the middle');
    await leave(tester);

    await open(tester, archeryMatch(rules: const ArcheryRules(isFar: true)));
    expect(sceneOn(tester).drift, isNull);
    expect(line(tester), 'The wind blows right, so aim left of the middle');
    await leave(tester);
  });

  testWidgets('an arrow that was refused is shot again', (tester) async {
    await open(tester, archeryMatch());
    fakes.moves.failure = const NetworkFailure();
    var finger = await drawBow(tester);
    await finger.up();
    await wait(tester, 600);
    expect(hint(tester), 'Drag to aim');
    expect(sceneOn(tester).stuck, isEmpty);
    fakes.moves.failure = null;
    finger = await drawBow(tester);
    await finger.up();
    await wait(tester, 400);
    expect(sceneOn(tester).flying, isNotNull);
    await leave(tester);
  });

  testWidgets('their arrow flies here too, and a lost one is told', (
    tester,
  ) async {
    final room = archeryAfter([(20, 10)]);
    await open(tester, room);
    expect(hint(tester), "Sara's turn");
    await fakes.moves.theirArrow(shotAt(room));
    await wait(tester, 400);
    expect(sceneOn(tester).flying?.seat, 1);
    await wait(tester, 1300);
    expect(line(tester), 'Sara: Dead centre');
    await wait(tester, 4000);
    expect(hint(tester), 'Drag to aim');

    final finger = await drawBow(tester);
    await finger.up();
    await wait(tester, 6000);
    await fakes.moves.theirArrow(null, isAuto: true);
    await wait(tester, 600);
    expect(line(tester), contains('Sara'));
    expect(sceneOn(tester).flying, isNull);
    await leave(tester);
  });

  testWidgets('a screen reader can shoot', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, archeryMatch());
    tester.semantics.tap(find.semantics.byLabel(RegExp('15 m')).first);
    await wait(tester, 400);
    expect(fakes.moves.seen, hasLength(1));
    await leave(tester);
    handle.dispose();
  });

  testWidgets('a whole match ends in its result', (tester) async {
    final arrows = [
      for (var n = 0; n < 17; n++)
        // Sara begins the second round.
        if (n.isEven != (n ~/ 6 == 1)) (10, 5) else (160, 20),
    ];
    final room = archeryAfter(arrows);
    await open(tester, room);
    await fakes.moves.theirArrow(shotAt(room, right: 200));
    await wait(tester, 7000);
    expect(find.text('Victory!'), findsOne);
    expect(find.text('90'), findsWidgets);
    await leave(tester);
  });

  testWidgets('the referee is waited for, and the arrow is shown only once', (
    tester,
  ) async {
    fakes.moves.wait = Completer();
    await open(tester, archeryMatch());
    final finger = await drawBow(tester);
    await finger.up();
    await wait(tester, 500);
    expect(sceneOn(tester).flying, isNotNull);
    fakes.moves.wait!.complete();
    await wait(tester, 2600);
    // It has landed, and doesn't fly again.
    expect(sceneOn(tester).flying, isNull);
    expect(sceneOn(tester).loose, isNotNull);
    await wait(tester, 2500);
    expect(hint(tester), "Sara's turn");
    await leave(tester);
  });
}
