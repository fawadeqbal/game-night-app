import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_design_system/src/theme/page_motion.dart';
import 'package:material_ui/material_ui.dart';

const _frame = Duration(milliseconds: 16);

void main() {
  /// How much of the page with [word] shows, from 0 to 1.
  double shown(WidgetTester tester, String word) => tester
      .widgetList<FadeTransition>(
        find.ancestor(
          of: find.text(word),
          matching: find.byType(FadeTransition),
        ),
      )
      .fold(1, (all, fade) => all * fade.opacity.value);

  Future<NavigatorState> open(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    final navigator = GlobalKey<NavigatorState>();
    var pages = const <Page<void>>[
      SteadyPage(
        key: ValueKey(1),
        child: Scaffold(body: Text('One')),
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
          child: Scaffold(body: Text('Two')),
        ),
      ],
    );
    await tester.pump();
    return navigator.currentState!;
  }

  testWidgets('two pages never show through each other', (tester) async {
    final navigator = await open(tester);
    Future<void> watch() async {
      for (var i = 0; i < 30; i++) {
        final one = find.text('One').evaluate().isEmpty
            ? 0.0
            : shown(tester, 'One');
        final two = find.text('Two').evaluate().isEmpty
            ? 0.0
            : shown(tester, 'Two');
        expect(one < .35 || two < .35, isTrue, reason: '$one and $two');
        await tester.pump(_frame);
      }
    }

    await watch();
    expect(shown(tester, 'Two'), 1);
    navigator.pop();
    await tester.pump();
    await watch();
    expect(shown(tester, 'One'), 1);
    expect(find.text('Two'), findsNothing);
  });

  testWidgets('going back begins at once', (tester) async {
    final navigator = await open(tester);
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.pump(_frame);
    }
    expect(shown(tester, 'Two'), lessThan(.2));
    await tester.pumpAndSettle();
  });

  testWidgets('a page uncovers slowly when two on top go at once', (
    tester,
  ) async {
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
                  child: Scaffold(body: Text('Page $i')),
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
    expect(shown(tester, 'Page 1'), 0);
    expect(shown(tester, 'Page 3'), greaterThan(.5));
    await tester.pumpAndSettle();
    expect(shown(tester, 'Page 1'), 1);
    expect(find.text('Page 3'), findsNothing);
  });

  testWidgets('a page that takes long to build misses nothing', (tester) async {
    await open(tester);
    await tester.pump(const Duration(milliseconds: 250));
    expect(shown(tester, 'Two'), lessThan(.1));
    await tester.pumpAndSettle();
    expect(shown(tester, 'Two'), 1);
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
