import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/entries.dart';
import 'package:material_ui/material_ui.dart';

const _width = 390.0;

/// Half size keeps 24 phones on one sheet small enough to commit. How close
/// each piece is to the web is checked at full size, in design_system.
const _scale = .5;

/// Loads every font the app bundles (the game's and the icons), so goldens
/// show real text instead of the test font's boxes.
Future<void> _loadFonts() async {
  final manifest = jsonDecode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<Object?>;
  for (final family in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family']! as String);
    for (final font
        in (family['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

/// [entry] on one phone wide tile, themed for [board] in [mode] and with
/// its animations at rest.
Widget _tile(CatalogEntry entry, Board board, Brightness mode) => SizedBox(
  width: _width,
  height: entry.height,
  child: MediaQuery(
    data: MediaQueryData(
      size: Size(_width, entry.height),
      platformBrightness: mode,
      disableAnimations: true,
    ),
    child: Theme(
      data: GameTheme.build(board, mode),
      child: Scaffold(body: Builder(builder: entry.builder)),
    ),
  ),
);

/// One sheet per entry: a column per board, light above dark.
///
/// After a wanted change, look at the new sheets before committing them:
/// `flutter test --update-goldens test/goldens_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  test('every golden has its own name', () {
    final slugs = [for (final entry in catalogEntries) entry.slug];
    expect(slugs.toSet(), hasLength(slugs.length));
  });

  for (final entry in catalogEntries) {
    testWidgets('${entry.slug} on every board, light and dark', (tester) async {
      // flutter_test draws shadows without blur unless told otherwise.
      debugDisableShadows = false;
      tester.view
        ..physicalSize =
            Size(_width * Board.values.length, entry.height * 2) * _scale
        ..devicePixelRatio = _scale;
      addTearDown(tester.view.reset);
      try {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Column(
              children: [
                for (final mode in [Brightness.light, Brightness.dark])
                  Row(
                    children: [
                      for (final board in Board.values)
                        _tile(entry, board, mode),
                    ],
                  ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${entry.slug}.png'),
        );
      } finally {
        debugDisableShadows = true;
      }
    });
  }
}
