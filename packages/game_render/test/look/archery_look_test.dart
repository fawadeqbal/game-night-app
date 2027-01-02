import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

const _out = String.fromEnvironment('OUT');

/// Pictures of the range as a phone shows it, for looking at only.
void main() {
  testWidgets('range', (tester) async {
    await tester.runAsync(() async {
      late ArcheryPictures pictures;
      Future<void> shot(
        String name,
        ArcheryScene Function(Size size) scene, {
        Size size = const Size(390, 844),
        double ratio = 2,
      }) async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)..scale(ratio);
        final watch = Stopwatch()..start();
        ArcheryPaint.paint(canvas, size, scene(size), pictures);
        final spent = watch.elapsedMicroseconds;
        final image = await recorder.endRecording().toImage(
          (size.width * ratio).round(),
          (size.height * ratio).round(),
        );
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_out/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data!.buffer.asUint8List());
        // ignore: avoid_print
        print('$name $spent us');
      }

      for (final d in const [15, 35, 50, 90]) {
        pictures = await ArcheryPictures.load(isFar: d > 35);
        final stand = ArcheryStand(
          ArcheryTarget.at(d),
          wind: 1.4,
          stuck: [
            StuckArrow(
              x: .08 * d / 50 + .03,
              z: -.06,
              way: const (.01, .999, -.05),
              seat: 1,
            ),
          ],
        );
        final much = 300.0 * 15 / d;
        for (final (n, up, pull) in const [
          (0, 0.0, 0.0),
          (1, .5, 0.0),
          (2, 1.0, 0.0),
          (3, 1.0, .5),
          (4, 1.0, 1.0),
        ]) {
          await shot(
            '${d}_$n',
            (_) => stand.aiming(
              x: pull < 1 ? -9000 * 15 / d : much,
              y: pull < 1 ? -7000 * 15 / d : 0,
              up: up,
              pull: pull,
              time: 1.3,
            ),
          );
        }
      }
      final far = ArcheryStand(ArcheryTarget.at(70), wind: 2.6);
      const table = (
        x: [(-.1, .06, 0), (.03, -.035, 1), (.19, .12, 2)],
        from: (-.42, 46.7, 1.5),
      );
      pictures = await ArcheryPictures.load(isFar: true);
      await shot(
        'table',
        (_) => ArcheryScene(
          distance: 50,
          wind: 2.4,
          time: 1.2,
          at: table.from,
          turn: .118,
          tilt: -.03,
          view: .60,
          soft: .6,
          stuck: [
            for (final (x, z, seat) in table.x)
              StuckArrow(x: x, z: z, way: (.01, 1, -.05), seat: seat),
          ],
        ),
        size: const Size(390, 462),
      );
      pictures = await ArcheryPictures.load(isFar: true);
      await shot(
        'wide',
        (_) => far.aiming(x: 0, y: 0, pull: 1, time: 1),
        size: const Size(1100, 700),
        ratio: 1,
      );
    });
  });
}
