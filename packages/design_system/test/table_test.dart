import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fonts.dart';
import 'helpers/pixels.dart';

Widget _coins(String text) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 4,
  children: [const CoinIcon(size: 17), Text(text)],
);

Widget _table({
  bool current = false,
  bool grand = false,
  bool locked = false,
  String? ribbon,
}) => SizedBox(
  width: 260,
  child: TableCard(
    name: 'Garden table',
    tagline: 'A calm start',
    light: const Color(0xFF56A57C),
    dark: const Color(0xFF1F5239),
    art: Container(height: 90, color: const Color(0xFF3C7A5A)),
    numbers: (
      TableNumber('Entry', _coins('100')),
      TableNumber('Prize', _coins('200')),
    ),
    status: const Text('12 playing'),
    current: current,
    grand: grand,
    locked: locked,
    ribbon: ribbon,
  ),
);

/// The table samples in tools/tokens/extract_components.py.
final _samples = <String, Widget>{
  'table': _table(),
  'table_on': _table(current: true, ribbon: 'Popular'),
  'table_grand': _table(grand: true),
  'table_locked': _table(locked: true),
};

const _sets = [
  (Board.classic, Brightness.light),
  (Board.arcade, Brightness.dark),
  (Board.ocean, Brightness.dark),
];

void main() {
  setUpAll(loadGameFonts);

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
          size: const Size(340, 300),
          viewHeight: 780,
          reference:
              'test/fixtures/components/${name}__${board.name}_${mode.name}.png',
        );
        expect(diff.over, lessThan(.025), reason: '$diff');
        expect(diff.mean, lessThan(4), reason: '$diff');
      });
    }
  }

  group('SwipePager', () {
    final changes = <int>[];
    final taps = <int>[];
    setUp(() {
      changes.clear();
      taps.clear();
    });

    Future<void> pump(
      WidgetTester tester, {
      TextDirection direction = TextDirection.ltr,
      bool reduced = false,
      double width = 390,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Directionality(
            textDirection: direction,
            child: Center(
              child: SizedBox(
                width: width,
                height: 300,
                child: SwipePager(
                  count: 4,
                  itemWidth: 280,
                  onChanged: changes.add,
                  onTap: taps.add,
                  itemBuilder: (context, i, {required current}) => Container(
                    height: 200,
                    color: GameColors.gold,
                    child: Text(current ? 'on $i' : 'off $i'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('a swipe moves to the next card', (tester) async {
      await pump(tester);
      expect(find.text('on 0'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-200, 0), 900);
      await tester.pumpAndSettle();
      expect(find.text('on 1'), findsOneWidget);
      expect(changes, [1]);
    });

    testWidgets('a tap centres a neighbour, then picks it', (tester) async {
      await pump(tester);
      final deck = tester.getRect(find.byType(PageView));
      await tester.tapAt(deck.centerRight - const Offset(12, 0));
      await tester.pumpAndSettle();
      expect(changes, [1]);
      expect(taps, isEmpty);
      await tester.tapAt(deck.center);
      expect(taps, [1]);
    });

    for (final direction in TextDirection.values) {
      testWidgets('arrow keys follow the strip in ${direction.name}', (
        tester,
      ) async {
        await pump(tester, direction: direction, reduced: true);
        Focus.of(tester.element(find.byType(PageView))).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(
          direction == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
        );
        await tester.pump();
        expect(changes, [1]);
      });
    }

    testWidgets('it stays on its card when the width changes', (tester) async {
      await pump(tester, reduced: true);
      await tester.fling(find.byType(PageView), const Offset(-200, 0), 900);
      await tester.pumpAndSettle();
      await pump(tester, reduced: true, width: 600);
      await tester.pumpAndSettle();
      expect(find.text('on 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('the middle card is flat, neighbours are smaller and dimmer', () {
      final middle = SlideLook.at(0, 280);
      expect(middle.opacity, 1);
      for (final x in [-140.0, 0.0, 140.0]) {
        final at = MatrixUtils.transformPoint(middle.transform, Offset(x, 50));
        expect((at - Offset(x, 50)).distance, closeTo(0, 1e-9));
      }
      final next = SlideLook.at(280, 280);
      expect(next.opacity, closeTo(.58, 1e-9));
      expect(next.transform.getMaxScaleOnAxis(), lessThan(1));
    });
  });
}
