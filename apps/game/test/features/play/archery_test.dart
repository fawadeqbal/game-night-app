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
        expect(hint(tester), 'Pull down to draw');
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

  testWidgets('one finger draws the bow, aims and lets the arrow go', (
    tester,
  ) async {
    await open(tester, archeryMatch());
    final still = sceneOn(tester);
    expect([still.bow!.pull, still.lit, still.isStill], [0, 0, true]);
    expect(find.byType(CarromFineWheel), findsNothing);

    final finger = await drawBow(tester);
    final held = sceneOn(tester);
    expect([held.bow!.pull, held.lit, held.isStill], [1, 1, true]);
    // The bow came up, and the eye went to the target.
    expect(held.bow!.slip.dy, lessThan(still.bow!.slip.dy));
    expect(held.view, lessThan(still.view / 3));
    expect(hint(tester), 'Aim and let go');
    final before = sceneOn(tester).aim;
    await finger.moveBy(const Offset(110, -40));
    await tester.pump(const Duration(milliseconds: 50));
    final moved = sceneOn(tester);
    expect(moved.aim.dx, greaterThan(before.dx));
    expect(moved.aim.dy, greaterThan(before.dy));
    expect(moved.bow!.pull, 1);
    expect([moved.at, moved.turn], [still.at, still.turn]);
    expect(fakes.moves.seen, isEmpty);

    await finger.up();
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

  testWidgets('a bow let go halfway shoots nothing and says why', (
    tester,
  ) async {
    await open(tester, archeryMatch());
    final finger = await drawBow(tester, far: 55);
    expect(sceneOn(tester).bow!.pull, inInclusiveRange(.3, .8));
    final wide = sceneOn(tester).view;
    await finger.up();
    await wait(tester, 100);
    expect(fakes.moves.seen, isEmpty);
    // The string and the bow go back, and don't jump.
    expect(sceneOn(tester).bow!.pull, inInclusiveRange(.01, .6));
    expect(sceneOn(tester).view, greaterThan(wide));
    await wait(tester, 600);
    expect(sceneOn(tester).bow!.pull, 0);
    expect(sceneOn(tester).view, ArcheryStand.openView);
    expect(hint(tester), 'Pull down to draw');
    expect(line(tester), 'Pull all the way down, then let go');
    await leave(tester);
  });

  testWidgets('a touch is no shot and no mistake', (tester) async {
    await open(tester, archeryMatch());
    final before = line(tester);
    await tester.tapAt(tester.getCenter(find.byType(ArcheryBoardArea)));
    await wait(tester, 300);
    expect(fakes.moves.seen, isEmpty);
    expect(line(tester), before);
    await leave(tester);
  });

  testWidgets('tired arms let the string down and nothing is lost', (
    tester,
  ) async {
    await open(tester, archeryMatch());
    final finger = await drawBow(tester);
    await wait(tester, 8400);
    expect(fakes.moves.seen, isEmpty);
    expect(line(tester), 'Your arms got tired. Pull down again');
    // The finger has to come off the range first.
    await finger.moveBy(const Offset(0, 5));
    await wait(tester, 400);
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
    final finger = await drawBow(tester);
    await finger.moveBy(const Offset(70, -40));
    await tester.pump(const Duration(milliseconds: 50));
    await finger.up();
    final shot = ArcheryEvent.shotIn(fakes.rooms.current!.lastMove!.data)!;
    await wait(tester, 6000);
    await fakes.moves.theirArrow(shotAt(fakes.rooms.current!));
    await wait(tester, 6000);
    expect(hint(tester), 'Pull down to draw');
    final again = await drawBow(tester);
    // The hands move it by less than a ring.
    final ring = ArcheryTarget.at(15).ring * 1000000 / 15;
    expect(sceneOn(tester).aim.dx, closeTo(shot.x, ring));
    await again.up();
    await leave(tester);
  });

  testWidgets('a line says to which side of the middle to aim', (tester) async {
    await open(tester, archeryMatch(wind: 1));
    expect(line(tester), 'Bring the sight to the middle');
    await leave(tester);

    await open(tester, archeryMatch(rules: const ArcheryRules(isFar: true)));
    expect(line(tester), 'The wind blows right, so aim left of the middle');
    await leave(tester);
  });

  testWidgets('an arrow that was refused is shot again', (tester) async {
    await open(tester, archeryMatch());
    fakes.moves.failure = const NetworkFailure();
    var finger = await drawBow(tester);
    await finger.up();
    await wait(tester, 600);
    expect(hint(tester), 'Pull down to draw');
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
    expect(hint(tester), 'Pull down to draw');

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
