import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/play/archery/archery_board_area.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';

import '../support/archery_hand.dart';
import '../support/fake_services.dart';
import '../support/looks.dart';
import '../support/pump_app.dart';
import '../support/samples.dart';

const _out = String.fromEnvironment('OUT');
const _which = String.fromEnvironment('WHICH', defaultValue: '.');

void main() {
  setUpAll(() async {
    await loadFonts();
    await loadAllLookArt();
  });
  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    fakes.config.kept.value = withArchery;
  });

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var at = 0; at < ms; at += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> shot(WidgetTester tester, String name) =>
      shoot(tester, '$_out/$name.png');

  for (final (name, look, locale) in const [
    ('', Look.base, Locale('en')),
    ('small_', Look.small, Locale('en')),
    ('ur_', Look.base, Locale('ur')),
  ]) {
    if (!RegExp(_which).hasMatch(name.isEmpty ? 'base_' : name)) continue;

    Future<void> open(WidgetTester tester, RoomSnapshot room) async {
      fakes.rooms.current = room;
      look.wear(tester, fakes);
      await tester.runAsync(
        () => ArcheryPictures.load(
          isFar: (room.room.rules as ArcheryRules).isFar,
        ),
      );
      final app = await pumpApp(
        tester,
        fakes,
        locale: locale,
        chance: Random(3),
      );
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      app.navigation.open('/room/abc234');
      await wait(tester, 1000);
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await wait(tester, 2500);
    }

    for (final isFar in [false, true]) {
      final range = isFar ? 'long' : 'short';
      testWidgets('$name$range', (tester) async {
        final room = archeryAfter(
          isFar
              ? [(60, 40), (-150, 30), (-90, -120), (30, -60), (180, 90)]
              : [(20, 35), (-70, 20), (-42, -60), (95, -15), (10, 88)],
          rules: ArcheryRules(isFar: isFar),
          players: 3,
        );
        await open(tester, room);
        await shot(tester, '$name${range}_1_theirs');
        await fakes.moves.theirArrow(shotAt(room, right: 40, up: -30));
        await wait(tester, 400);
        await shot(tester, '$name${range}_2_flies');
        await wait(tester, 1500);
        await shot(tester, '$name${range}_3_lands');
        await wait(tester, 5000);
        await shot(tester, '$name${range}_4_mine');
        final finger = await drawBow(tester, far: 60);
        await shot(tester, '$name${range}_5_drawing');
        await finger.moveBy(const Offset(0, 70));
        await wait(tester, 700);
        // Onto the middle.
        for (var i = 0; i < 40; i++) {
          final off = sceneOn(tester).aim + Offset(isFar ? 2200 : 300, 0);
          final ring = ArcheryTarget.at(isFar ? 50 : 15);
          await finger.moveBy(
            Offset(-off.dx, off.dy) *
                (.15 / (2 * ArcheryStand(ring, wind: 0).handReach / 844 * .6)),
          );
          await tester.pump(const Duration(milliseconds: 40));
        }
        await shot(tester, '$name${range}_6_full');
        await finger.up();
        await tester.pump();
        for (final (i, ms) in [120, 150, 200, 200, 200, 250, 900].indexed) {
          await wait(tester, ms);
          await shot(tester, '$name${range}_7_shot_$i');
        }
        await wait(tester, 3000);
        await shot(tester, '$name${range}_8_after');
      });
    }

    testWidgets('${name}setup', (tester) async {
      look.wear(tester, fakes);
      final app = await pumpApp(tester, fakes, locale: locale);
      Future<void> go(String to, String as) async {
        app.navigation.open(to);
        await wait(tester, 1500);
        await shot(tester, '$name$as');
      }

      await go('/cpu/archery', 'setup_1_computer');
      for (final word in ['Customize', 'بدلیں']) {
        if (find.text(word).evaluate().isEmpty) continue;
        await tester.tap(find.text(word).last);
        await wait(tester, 900);
        await shot(tester, '${name}setup_2_rules');
      }
      await go('/quick/archery', 'setup_3_tables');
      await go('/home', 'setup_4_home');
    });

    testWidgets('${name}result', (tester) async {
      final room = archeryAfter([
        for (var n = 0; n < 17; n++)
          if (n.isEven != (n ~/ 6 == 1))
            (10 + n * 3, 5 - n * 2)
          else
            (80 - n * 2, 20 + n),
      ], rules: const ArcheryRules(isFar: true));
      await open(tester, room);
      await fakes.moves.theirArrow(shotAt(room, right: 140, up: 60));
      await wait(tester, 9000);
      await shot(tester, '${name}result');
    });
  }
}
