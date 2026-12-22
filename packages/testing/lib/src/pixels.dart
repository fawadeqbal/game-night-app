import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/src/workspace.dart';
import 'package:material_ui/material_ui.dart';

/// How far a Flutter render is from a web reference shot.
final class PixelDiff {
  const PixelDiff(this.mean, this.over, this.worst);

  /// Mean difference per channel, 0 to 255.
  final double mean;

  /// Share of pixels where some channel is off by more than 48 (a visible
  /// difference, not anti-aliasing).
  final double over;

  final int worst;

  @override
  String toString() =>
      'mean ${mean.toStringAsFixed(2)}, '
      '${(over * 100).toStringAsFixed(2)}% pixels visibly off, worst $worst';
}

Future<Uint8List> _rgba(ui.Image image) async =>
    (await image.toByteData())!.buffer.asUint8List();

PixelDiff _compare(Uint8List a, Uint8List b) {
  var sum = 0;
  var over = 0;
  var worst = 0;
  for (var p = 0; p < a.length; p += 4) {
    var px = 0;
    for (var c = 0; c < 3; c++) {
      final d = (a[p + c] - b[p + c]).abs();
      sum += d;
      if (d > px) px = d;
    }
    if (px > 48) over++;
    if (px > worst) worst = px;
  }
  final pixels = a.length ~/ 4;
  return PixelDiff(sum / (pixels * 3), over / pixels, worst);
}

/// Renders [child] the way tools/tokens/extract_components.py shoots the
/// web: a [size] box of the board's felt colour, 20 px padding, child at the
/// top, 1x. With [page], [child] is a whole page instead, with no box or
/// padding round it. Returns how far it is from [reference] (a PNG path).
Future<PixelDiff> diffAgainstWeb(
  WidgetTester tester, {
  required Widget child,
  required Board board,
  required Brightness mode,
  required String reference,
  Size size = const Size(340, 150),
  double? viewHeight,
  bool page = false,
}) async {
  // flutter_test draws shadows without blur unless told otherwise.
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
  // As wide as the page the web shots were taken on (390 px), and as tall
  // as the box unless the sample's page was taller.
  tester.view
    ..physicalSize = Size(390, viewHeight ?? size.height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  final frame = page
      ? Material(type: MaterialType.transparency, child: child)
      : Builder(
          builder: (context) => ColoredBox(
            color: GameColors.of(context).felt,
            child: Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Align(alignment: Alignment.topLeft, child: child),
              ),
            ),
          ),
        );
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: GameTheme.build(board, mode),
      home: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: SizedBox.fromSize(size: size, child: frame),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return _diff(tester, boundary, reference);
}

/// How far what is on the screen now is from [reference], a shot of a whole
/// page such as `base/auth/email.png`. Set the view to its size first, with
/// [usePhone].
Future<PixelDiff> screenAgainstWeb(WidgetTester tester, String reference) =>
    _diff(
      tester,
      _boundaryOf(tester),
      '${workspace.path}/test/reference/$reference',
    );

/// A phone of [size], 1x and with real shadows, for the rest of the test.
void usePhone(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
}

/// Saves what is on the screen as a PNG, twice as sharp, to show to people.
Future<void> shoot(WidgetTester tester, String file) async {
  final boundary = _boundaryOf(tester);
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(file)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Wrap the app in this for [screenAgainstWeb] and [shoot].
class ScreenShot extends StatelessWidget {
  const ScreenShot({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: child);
}

RenderRepaintBoundary _boundaryOf(WidgetTester tester) =>
    tester.renderObject<RenderRepaintBoundary>(
      find
          .descendant(
            of: find.byType(ScreenShot),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );

Future<PixelDiff> _diff(
  WidgetTester tester,
  RenderRepaintBoundary boundary,
  String reference,
) async => (await tester.runAsync(() async {
  final mine = await boundary.toImage();
  final codec = await ui.instantiateImageCodec(
    File(reference).readAsBytesSync(),
  );
  final web = (await codec.getNextFrame()).image;
  expect((mine.width, mine.height), (web.width, web.height));
  // DUMP_DIR=/tmp/x flutter test ... writes each render, for a side by side.
  final dump = Platform.environment['DUMP_DIR'];
  if (dump != null) {
    final png = await mine.toByteData(format: ui.ImageByteFormat.png);
    final name = reference.split('/reference/').last.replaceAll('/', '_');
    File('$dump/$name').writeAsBytesSync(png!.buffer.asUint8List());
  }
  return _compare(await _rgba(mine), await _rgba(web));
}))!;
