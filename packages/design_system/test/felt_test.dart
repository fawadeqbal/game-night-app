import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

const _w = 180;
const _h = 240;

/// Most any one channel may differ from Chrome. Gradients are dithered
/// differently by Skia in Chrome and in the test renderer.
const _tolerance = 2;

Future<Uint8List> _rgba(ui.Image image) async =>
    (await image.toByteData())!.buffer.asUint8List();

void main() {
  // The premium boards are only in this app.
  for (final board in Board.values.where((board) => board.table == null)) {
    for (final mode in Brightness.values) {
      final name = '${board.name}_${mode.name}';
      testWidgets('$name felt matches the web', (tester) async {
        final colors = GameColors.resolve(board, mode);
        final recorder = ui.PictureRecorder();
        FeltPainter(
          board: board,
          felt: colors.felt,
          felt2: colors.felt2,
        ).paint(Canvas(recorder), const Size(_w + 0.0, _h + 0.0));
        final (mine, web) = await tester.runAsync(() async {
          final img = await recorder.endRecording().toImage(_w, _h);
          final codec = await ui.instantiateImageCodec(
            File('test/fixtures/felt/$name.png').readAsBytesSync(),
          );
          final ref = (await codec.getNextFrame()).image;
          return (await _rgba(img), await _rgba(ref));
        }) as (Uint8List, Uint8List);

        var worst = 0;
        var at = 0;
        for (var i = 0; i < mine.length; i++) {
          if (i % 4 == 3) continue;
          final d = (mine[i] - web[i]).abs();
          if (d > worst) (worst, at) = (d, i ~/ 4);
        }
        expect(
          worst,
          lessThanOrEqualTo(_tolerance),
          reason: 'worst pixel (${at % _w}, ${at ~/ _w}) is off by $worst',
        );
      });
    }
  }

  testWidgets('Felt takes its board and colours from the theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.galaxy, Brightness.dark),
        home: const Felt(),
      ),
    );
    final painter =
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(Felt),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as FeltPainter;
    final dark = GameColors.resolve(Board.galaxy, Brightness.dark);
    expect(painter.board, Board.galaxy);
    expect(painter.felt, dark.felt);
  });
}
