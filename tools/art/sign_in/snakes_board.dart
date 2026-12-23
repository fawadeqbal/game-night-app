// ignore_for_file: depend_on_referenced_packages
// The snakes and ladders board of the sign-in picture, as the game draws it.
// `render.sh` runs it as a test, because that can draw without a phone.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_game_render/src/snakes/snakes_frame.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('draws the board', (tester) async {
    debugDisableShadows = false;
    await tester.runAsync(loadGameFonts);
    await tester.runAsync(BoardGrain.tiles.load);
    tester.view
      ..physicalSize = const Size(1080, 1080)
      ..devicePixelRatio = 3;
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: const SizedBox.square(
              dimension: 340,
              child: SnakesFrame(
                isMyTurn: false,
                child: SnakesBoardView(
                  level: SnakesLevel.medium,
                  start: '',
                  pawns: [],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() async {
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File(Platform.environment['SNAKES_PNG']!)
          .writeAsBytesSync(png!.buffer.asUint8List());
    });
    debugDisableShadows = true;
    await tester.pumpWidget(const SizedBox());
  });
}
