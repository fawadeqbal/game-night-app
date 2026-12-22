import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:gn_widgetbook/entries.dart';
import 'package:material_ui/material_ui.dart';

const _width = 390.0;

/// Half size keeps 24 phones on one sheet small enough to commit. How close
/// each piece is to the web is checked at full size, in design_system.
const _scale = .5;

/// The premium boards differ only where a table is drawn from pictures. The
/// games show those, in the app's `premium_looks_test.dart`.
final _boards = Board.values.where((board) => board.table == null).toList();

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
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.tiles.load();
    await loadAllLookArt();
  });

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
            Size(_width * _boards.length, entry.height * 2) * _scale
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
                      for (final board in _boards) _tile(entry, board, mode),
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
