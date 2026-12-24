import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_design_system/src/game/table_card_parts.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

Widget _table({String prize = '200', Widget? status, bool locked = false}) =>
    TableCard(
      name: 'Harbour Club',
      tagline: 'Your first real stakes',
      scene: TableScene.harbour,
      light: const Color(0xFF3FC1A8),
      dark: const Color(0xFF146E66),
      entry: TableNumber('Entry', CoinText(CoinText.amount(100))),
      prize: TableNumber('Prize', Text(prize)),
      status: status,
      locked: locked,
      ribbon: 'Popular',
    );

void main() {
  setUpAll(() async {
    await loadGameFonts();
    await loadAllLookArt();
  });

  group('TableCard', () {
    Future<void> pump(
      WidgetTester tester,
      Widget card, {
      double width = 340,
      double text = 1,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(text)),
          child: Center(
            child: SizedBox(width: width, child: card),
          ),
        ),
      ),
    );

    for (final (width, text) in [(340.0, 1.0), (180.0, 1.0), (340.0, 2.0)]) {
      testWidgets('has the prize in its middle at $width, text x$text', (
        tester,
      ) async {
        await pump(
          tester,
          _table(prize: '2,000', status: const Text('12 playing')),
          width: width,
          text: text,
        );
        final card = tester.getRect(find.byType(TableCard));
        final prize = tester.getRect(find.text('2,000'));
        expect(card.height, closeTo(TableCard.heightFor(width), .01));
        expect(prize.center.dx, closeTo(card.center.dx, 1));
        expect(prize.center.dy, closeTo(card.center.dy, card.height * .12));
        expect(find.text('12 playing'), findsOne);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('shows a lock only on a table that is not open', (
      tester,
    ) async {
      await pump(tester, _table());
      expect(find.byType(TableLock), findsNothing);
      await pump(tester, _table(locked: true));
      expect(find.byType(TableLock), findsOne);
    });

    test('every scene has its picture', () {
      for (final scene in TableScene.values) {
        final image = scene.art.image!;
        expect(
          image.width / image.height,
          closeTo(TableCard.size.aspectRatio, .01),
          reason: scene.name,
        );
      }
    });

    test('a table has the scene of its name, or one as grand', () {
      TableScene of(String name, int tier) =>
          TableScene.ofTable(name, tier: tier, topTier: 12);
      expect(of('Royal Court', 0), TableScene.royal);
      expect(of('Somewhere new', 0), TableScene.cafe);
      expect(of('Somewhere new', 12), TableScene.emperor);
    });
  });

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
      int initial = 0,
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
                  initial: initial,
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

    testWidgets('it goes to a first card known only later', (tester) async {
      await pump(tester);
      await pump(tester, initial: 2);
      await tester.pumpAndSettle();
      expect(find.text('on 2'), findsOneWidget);
      expect(
        tester.getCenter(find.text('on 2')).dx,
        closeTo(tester.getCenter(find.byType(PageView)).dx, 140),
      );
    });

    testWidgets('it stays where the player went', (tester) async {
      await pump(tester);
      await tester.fling(find.byType(PageView), const Offset(-200, 0), 900);
      await tester.pumpAndSettle();
      await pump(tester, initial: 3);
      await tester.pumpAndSettle();
      expect(find.text('on 1'), findsOneWidget);
    });

    test('the middle card is flat, neighbours are smaller', () {
      final middle = SlideLook.at(0, 280);
      for (final x in [-140.0, 0.0, 140.0]) {
        final at = MatrixUtils.transformPoint(middle.transform, Offset(x, 50));
        expect((at - Offset(x, 50)).distance, closeTo(0, 1e-9));
      }
      final next = SlideLook.at(280, 280);
      expect(next.transform.entry(0, 0), closeTo(.9, 1e-9));
    });
  });
}
