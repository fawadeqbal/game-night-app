import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_design_system/src/theme/page_motion.dart';
import 'package:material_ui/material_ui.dart';

const _frame = Duration(milliseconds: 16);

void main() {
  /// How much of the page with [word] shows, from 0 to 1.
  double shown(WidgetTester tester, String word) => tester
      .widgetList<Opacity>(
        find.ancestor(of: find.text(word), matching: find.byType(Opacity)),
      )
      .fold(1, (all, fade) => all * fade.opacity);

  /// How far what glides in the page with [word] is from its place.
  double away(WidgetTester tester, String word) =>
      tester.getTopLeft(find.text(word)).dx;

  Future<NavigatorState> open(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    final navigator = GlobalKey<NavigatorState>();
    var pages = const <Page<void>>[
      SteadyPage(
        key: ValueKey(1),
        child: Scaffold(
          body: PageArrival(
            child: Align(alignment: Alignment.topLeft, child: Text('One')),
          ),
        ),
      ),
    ];
    late StateSetter change;
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(
          Board.classic,
          Brightness.light,
        ).copyWith(platform: platform),
        home: StatefulBuilder(
          builder: (context, setState) {
            change = setState;
            return Navigator(
              key: navigator,
              pages: pages,
              onDidRemovePage: (page) => pages = [...pages]..remove(page),
            );
          },
        ),
      ),
    );
    change(
      () => pages = [
        ...pages,
        const SteadyPage(
          key: ValueKey(2),
          child: Scaffold(
            body: PageArrival(
              child: Align(alignment: Alignment.topLeft, child: Text('Two')),
            ),
          ),
        ),
      ],
    );
    await tester.pump();
    return navigator.currentState!;
  }

  testWidgets('the bar stands still while the page glides in', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    Widget page(String word) =>
        GamePage(title: 'Title $word', onBack: () {}, child: Text(word));
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: page('one'),
      ),
    );
    final bar = tester.getTopLeft(find.text('Title one'));
    final rest = tester.getTopLeft(find.text('one'));
    unawaited(
      navigator.currentState!.push(
        SteadyPage(child: page('two')).createRoute(navigator.currentContext!),
      ),
    );
    await tester.pump();
    await tester.pump(_frame);
    var glided = false;
    while (tester.binding.hasScheduledFrame) {
      expect(tester.getTopLeft(find.text('Title two')), bar);
      expect(shown(tester, 'Title two'), 1);
      glided |= tester.getTopLeft(find.text('two')).dx > rest.dx;
      await tester.pump(_frame);
    }
    expect(glided, isTrue);
    expect(tester.getTopLeft(find.text('two')), rest);
  });

  testWidgets('going back shows the last page at once', (tester) async {
    final navigator = await open(tester);
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pump();
    await tester.pump(_frame);
    expect(shown(tester, 'Two'), 0);
    expect(shown(tester, 'One'), 1);
    expect(away(tester, 'One'), lessThan(0));
    await tester.pumpAndSettle();
    expect(away(tester, 'One'), 0);
    expect(find.text('Two'), findsNothing);
  });

  testWidgets('a page glides back when two on top go at once', (tester) async {
    final pages = ValueNotifier(1);
    addTearDown(pages.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: ValueListenableBuilder(
          valueListenable: pages,
          builder: (context, count, _) => Navigator(
            onDidRemovePage: (_) {},
            pages: [
              for (var i = 1; i <= count; i++)
                SteadyPage(
                  key: ValueKey(i),
                  child: Scaffold(
                    body: PageArrival(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text('Page $i'),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    for (final count in [2, 3]) {
      pages.value = count;
      await tester.pumpAndSettle();
    }
    pages.value = 1;
    await tester.pump();
    await tester.pump(_frame);
    await tester.pump(_frame);
    expect(shown(tester, 'Page 1'), 1);
    expect(away(tester, 'Page 1'), lessThan(0));
    await tester.pumpAndSettle();
    expect(away(tester, 'Page 1'), 0);
    expect(find.text('Page 3'), findsNothing);
  });

  testWidgets('a page that takes long to build misses nothing', (tester) async {
    await open(tester);
    await tester.pump(const Duration(milliseconds: 250));
    expect(away(tester, 'Two'), greaterThan(20));
    await tester.pumpAndSettle();
    expect(away(tester, 'Two'), 0);
  });

  testWidgets('the iPhone keeps its swipe from the edge', (tester) async {
    await open(tester, platform: TargetPlatform.iOS);
    await tester.pumpAndSettle();
    await tester.flingFrom(const Offset(5, 300), const Offset(500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsNothing);
    expect(find.text('One'), findsOne);
  });

  test('the motion never skips, and ends', () {
    final motion = SteadyMotion(
      from: 0,
      isForward: true,
      length: const Duration(milliseconds: 300),
    );
    expect(motion.x(0), 0);
    expect(motion.x(2), closeTo(.11, .01));
    expect(motion.isDone(2), isFalse);
    var time = 2.0;
    while (!motion.isDone(time)) {
      motion.x(time += 1 / 60);
    }
    expect(time - 2, closeTo(.27, .02));
  });
}
