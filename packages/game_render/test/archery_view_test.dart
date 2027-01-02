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
}
