import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

void main() {
  testWidgets('a browser goes through a shot before it shows the range', (
    tester,
  ) async {
    for (final distance in [15, 90]) {
      final pictures = await tester.runAsync(
        () => ArcheryPictures.load(isFar: distance > 30),
      );
      final scene = ValueNotifier<ArcheryScene?>(
        ArcheryStand(
          ArcheryTarget.at(distance),
          wind: 0,
        ).aiming(x: 0, y: 0, pull: 0, time: 0),
      );
      addTearDown(scene.dispose);
      await tester.pumpWidget(
        ArcheryView(
          key: ValueKey(distance),
          pictures: pictures,
          scene: scene,
          rehearses: true,
        ),
      );
      var moments = 0;
      while (tester.binding.hasScheduledFrame) {
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(++moments, lessThan(80));
      }
      expect(moments, greaterThan(15));
      await tester.pumpWidget(const SizedBox());
      ArcheryPictures.letGo();
    }
  });

  test('a target further away looks smaller, and the eye comes closer as the '
      'string is drawn', () {
    const size = Size(412, 915);
    double wide(int distance, {double pull = 0}) {
      final target = ArcheryTarget.at(distance);
      final scene = ArcheryStand(
        target,
        wind: 0,
      ).aiming(x: 0, y: 0, up: pull, pull: pull, time: 0);
      final camera = ArcheryPaint.cameraOf(size, scene, .46);
      final far = distance.toDouble();
      Offset at(double x) => camera.show((x, far, ArcheryTarget.middle));
      return (at(target.radius) - at(-target.radius)).dx;
    }

    for (final pull in [0.0, 1.0]) {
      for (final all in [ArcheryTarget.near, ArcheryTarget.far]) {
        for (var n = 1; n < all.length; n++) {
          expect(
            wide(all[n], pull: pull) / wide(all[n - 1], pull: pull),
            closeTo(all[n - 1] / all[n], .01),
          );
        }
      }
    }
    // The nearest fits on the phone, and the furthest can still be aimed at.
    expect(wide(10, pull: 1), lessThan(size.width));
    expect(wide(90, pull: 1), greaterThan(70));
    expect(wide(90), lessThan(wide(90, pull: 1) / 4));
  });

  test('the target goes back to its place for the next round', () {
    final stand = ArcheryStand(ArcheryTarget.at(25), wind: 0);
    ArcheryScene at(double walked) => stand.aiming(
      x: 0,
      y: 0,
      up: 0,
      pull: 0,
      time: 0,
      from: 15,
      walked: walked,
    );
    expect(at(0).distance, 15);
    expect(at(.5).distance, closeTo(20, .01));
    expect([at(1).distance, at(1).isStill, at(.5).isStill], [25, true, false]);
  });

  test('the shot goes on from what its archer saw', () {
    for (final distance in [15, 90]) {
      final stand = ArcheryStand(ArcheryTarget.at(distance), wind: 1);
      final flight = ArcheryFlight.of(
        const ArcheryShot(x: 300, y: 200, held: 2000),
        target: stand.target,
        wind: const ArcheryWind(10),
        seed: 3,
      );
      final film = ArcheryFilm(
        stand: stand,
        flight: flight,
        seat: 0,
        fromX: 300,
        fromY: 200,
        fromPull: 1,
      );
      final before = stand.aiming(x: 300, y: 200, pull: 1, time: 1);
      final after = film.at(0, const Size(412, 915), time: 1);
      expect(after.view, closeTo(before.view, .0001));
      expect([after.zoom, after.aim], [before.zoom, before.aim]);
      expect(after.tilt, closeTo(before.tilt, .0001));
      expect(after.bow!.size, closeTo(before.bow!.size, .001));
    }
  });
}
