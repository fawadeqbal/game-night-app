import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

Widget _turned(double x, double y) => SizedBox.square(
  dimension: 92,
  child: CustomPaint(painter: DiePainter(turn: dieTurn(x, y))),
);

/// The die samples in tools/tokens/extract_components.py.
final _samples = <String, Widget>{
  'die_1': const Die(value: 1),
  'die_6': const Die(value: 6),
  'die_turned': _turned(-22, 30),
  'die_corner': _turned(-35, 45),
};

const _sets = [
  (Board.classic, Brightness.light),
  (Board.arcade, Brightness.dark),
  (Board.ocean, Brightness.dark),
];

Future<void> _pump(WidgetTester tester, Widget die, {bool reduced = false}) =>
    tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: die),
        ),
      ),
    );

/// Matches a turn to within float error.
Matcher _near(Matrix4 m) => pairwiseCompare<double, double>(
  m.storage,
  (a, b) => (a - b).abs() < 1e-9,
  'within 1e-9 of',
);

void main() {
  setUpAll(loadAllLookArt);

  for (final MapEntry(key: name, value: widget) in _samples.entries) {
    for (final (board, mode) in _sets) {
      testWidgets('$name on ${board.name} ${mode.name} matches the web', (
        tester,
      ) async {
        final diff = await diffAgainstWeb(
          tester,
          child: widget,
          board: board,
          mode: mode,
          size: const Size(340, 160),
          reference:
              'test/fixtures/components/${name}__${board.name}_${mode.name}.png',
        );
        // On the web the corners of a turned die are open, and its shadow lies
        // over it. Here it is one round body.
        final isTurned = name == 'die_turned' || name == 'die_corner';
        expect(diff.over, lessThan(isTurned ? .065 : .025), reason: '$diff');
        expect(diff.mean, lessThan(isTurned ? 13 : 4), reason: '$diff');
      });
    }
  }

  DiePainter painter(WidgetTester tester) =>
      tester
              .widget<MovingPaint>(
                find.descendant(
                  of: find.byType(Die),
                  matching: find.byType(MovingPaint),
                ),
              )
              .painter()!
          as DiePainter;

  testWidgets('a new value hops and turns to it over 1.05 s', (tester) async {
    await _pump(tester, const Die(value: 1));
    expect(painter(tester).turn.storage, _near(dieTurn(0, 0)));
    await _pump(tester, const Die(value: 3));
    await tester.pump(const Duration(milliseconds: 262));
    expect(painter(tester).hop, lessThan(-60));
    await tester.pumpAndSettle();
    expect(painter(tester).hop, 0);
    expect(painter(tester).turn.storage, _near(dieTurn(720, 1080 - 90)));
    expect(find.bySemanticsLabel('3'), findsOneWidget);
  });

  testWidgets('it tumbles while rolling and lands on the result', (
    tester,
  ) async {
    await _pump(tester, const Die(value: 2));
    await _pump(tester, const Die(value: 2, rolling: true));
    await tester.pump(const Duration(milliseconds: 125));
    expect(painter(tester).turn.storage, _near(dieTurn(0, 180, 45)));
    await _pump(tester, const Die(value: 5));
    await tester.pumpAndSettle();
    expect(painter(tester).turn.storage, _near(dieTurn(90 + 720, 1080)));
    expect(painter(tester).lucky, isFalse);
  });

  testWidgets('with reduced motion it shows the result at once', (
    tester,
  ) async {
    await _pump(tester, const Die(value: 1), reduced: true);
    await _pump(tester, const Die(value: 6, rolling: true), reduced: true);
    expect(tester.hasRunningAnimations, isFalse);
    await _pump(tester, const Die(value: 6), reduced: true);
    await tester.pump();
    expect(painter(tester).turn.storage, _near(dieTurn(720, 180 + 1080)));
    expect(painter(tester).lucky, isTrue);
  });

  testWidgets('nothing shows through a die, however it lies', (tester) async {
    const table = Color(0xFF00FF00);
    for (final skin in DiceSkin.values) {
      for (final (x, y) in const [
        (-35.0, 45.0),
        (-22.0, 30.0),
        (150.0, 200.0),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..drawColor(table, BlendMode.src)
          ..translate(54, 54);
        DiePainter(
          turn: dieTurn(x, y),
          skin: skin,
          sharpness: 1,
        ).paint(canvas, const Size.square(92));
        final image = recorder.endRecording().toImageSync(200, 200);
        final data = (await tester.runAsync(image.toByteData))!;
        // Out from the middle to where the die surely ends.
        for (var turn = 0; turn < 360; turn += 5) {
          for (var far = 0.0; far < 46; far += 1) {
            final at =
                const Offset(100, 100) +
                Offset.fromDirection(turn * math.pi / 180, far);
            final pixel = (at.dy.round() * 200 + at.dx.round()) * 4;
            final isTable =
                data.getUint8(pixel) < 60 &&
                data.getUint8(pixel + 1) > 200 &&
                data.getUint8(pixel + 2) < 60;
            expect(isTable, isFalse, reason: '${skin.name} at $at');
          }
        }
        image.dispose();
      }
    }
  });

  testWidgets('the corners of a turned die are closed', (tester) async {
    for (final skin in DiceSkin.values) {
      final turn = dieTurn(-35, 45);
      final recorder = ui.PictureRecorder();
      DiePainter(turn: turn, skin: skin, sharpness: 2).paint(
        Canvas(recorder)
          ..scale(2)
          ..translate(54, 54),
        const Size.square(92),
      );
      final image = recorder.endRecording().toImageSync(400, 400);
      final data = (await tester.runAsync(image.toByteData))!;
      final body = skin.body.toARGB32();
      // Where three faces meet. What fills the die would show as one colour.
      final nearest = [
        for (final x in const [-46.0, 46.0])
          for (final y in const [-46.0, 46.0])
            for (final z in const [-46.0, 46.0])
              (turn.clone()..translateByDouble(x, y, z, 1)).storage,
      ].reduce((a, b) => a[14] > b[14] ? a : b);
      final at = Offset(100 + nearest[12], 100 + nearest[13]) * 2;
      var filling = 0;
      for (var x = -8; x <= 8; x++) {
        for (var y = -8; y <= 8; y++) {
          final pixel = ((at.dy + y).round() * 400 + (at.dx + x).round()) * 4;
          final rgb =
              data.getUint8(pixel) << 16 |
              data.getUint8(pixel + 1) << 8 |
              data.getUint8(pixel + 2);
          if (rgb == body & 0xFFFFFF) filling++;
        }
      }
      expect(filling, lessThan(20), reason: skin.name);
      image.dispose();
    }
  });

  testWidgets('a die is round at its corners, however it lies', (tester) async {
    const table = Color(0xFF00FF00);
    for (final skin in DiceSkin.values) {
      for (final (x, y) in const [(0.0, 0.0), (-8.0, 7.0), (-22.0, 30.0)]) {
        final turn = dieTurn(x, y);
        final recorder = ui.PictureRecorder();
        DiePainter(turn: turn, skin: skin, below: (60, 8), sharpness: 2).paint(
          Canvas(recorder)
            ..drawColor(table, BlendMode.src)
            ..scale(2)
            ..translate(54, 54),
          const Size.square(92),
        );
        final image = recorder.endRecording().toImageSync(400, 400);
        final data = (await tester.runAsync(image.toByteData))!;
        // The corners that a cube with sharp ones would have on its outline.
        final sharp = [
          for (final x in const [-46.0, 46.0])
            for (final y in const [-46.0, 46.0])
              for (final z in const [-46.0, 46.0])
                (turn.clone()..translateByDouble(x, y, z, 1)).storage,
        ].map((at) => Offset(at[12], at[13])).toList();
        final farthest = sharp.reduce(
          (a, b) => a.dx + a.dy.abs() > b.dx + b.dy.abs() ? a : b,
        );
        // Two points in from it there is still nothing of the die.
        final at =
            (const Offset(100, 100) +
                farthest -
                farthest / farthest.distance * 2) *
            2;
        final pixel = (at.dy.round() * 400 + at.dx.round()) * 4;
        expect(
          [for (var i = 0; i < 3; i++) data.getUint8(pixel + i)],
          [0, 255, 0],
          reason: '${skin.name} turned by $x and $y',
        );
        image.dispose();
      }
    }
  });

  // After a wanted change: `flutter test --update-goldens test/die_test.dart`.
  testWidgets('every design, turned', (tester) async {
    const room = 150.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawColor(const Color(0xFF14142A), BlendMode.src);
    for (final (at, skin) in DiceSkin.values.indexed) {
      canvas
        ..save()
        ..translate(room * (at % 4) + 29, room * (at ~/ 4) + 24);
      final (x, y) = at.isEven ? (-28.0, 38.0) : (25.0, -32.0);
      DiePainter(
        turn: dieTurn(x, y, 12),
        skin: skin,
      ).paint(canvas, const Size.square(92));
      canvas.restore();
    }
    final image = recorder.endRecording().toImageSync(600, 600);
    await expectLater(image, matchesGoldenFile('goldens/dice_turned.png'));
    image.dispose();
  });

  testWidgets('the die that is a button never fades', (tester) async {
    for (final onPressed in [null, () {}]) {
      await _pump(
        tester,
        DieButton(label: 'Roll', value: 4, size: 92, onPressed: onPressed),
      );
      expect(
        find.ancestor(of: find.byType(Die), matching: find.byType(Opacity)),
        findsNothing,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the line along the bar runs under the die', (tester) async {
    const die = Color(0xFF203040);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: Align(
          alignment: Alignment.bottomCenter,
          child: RepaintBoundary(
            key: key,
            child: const GameHud(
              center: SizedBox.square(
                dimension: 40,
                child: OverflowBox(
                  maxHeight: 200,
                  child: ColoredBox(color: die, child: SizedBox.expand()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final (image, data) = (await tester.runAsync(() async {
      final image = await box.toImage();
      return (image, (await image.toByteData())!);
    }))!;
    for (var y = 0; y < 4; y++) {
      final pixel = (y * image.width + image.width ~/ 2) * 4;
      expect(
        [for (var at = 0; at < 3; at++) data.getUint8(pixel + at)],
        [0x20, 0x30, 0x40],
      );
    }
    image.dispose();
  });
}
