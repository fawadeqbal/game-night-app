import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(loadFonts);

  late List<String> done;
  setUp(() => done = []);

  Future<void> pump(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
  }) {
    SwipeAction action(String label, SwipeTone tone) => SwipeAction(
      label: label,
      icon: GameIcons.swipeLeave,
      tone: tone,
      onSelected: () => done.add(label),
    );
    return tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: Directionality(
          textDirection: direction,
          child: Center(
            child: SizedBox(
              width: 320,
              child: SwipeActions(
                start: [action('Invite', SwipeTone.blue)],
                end: [
                  action('Delete', SwipeTone.red),
                  action('Leave', SwipeTone.gray),
                ],
                child: RoomRow(
                  name: 'Friday night',
                  detail: 'Kat',
                  status: 'Waiting',
                  mood: RoomMood.waiting,
                  onPressed: () => done.add('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> swipe(WidgetTester tester, double by) async {
    await tester.drag(find.byType(SwipeActions), Offset(by, 0));
    await tester.pumpAndSettle();
  }

  testWidgets('part of the way shows what can be done', (tester) async {
    await pump(tester);
    await swipe(tester, -120);
    expect(find.text('Delete'), findsOne);
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(done, ['Leave']);
    expect(find.text('Leave'), findsNothing);
  });

  testWidgets('a tap on an open row only closes it', (tester) async {
    await pump(tester);
    await swipe(tester, 60);
    expect(find.text('Invite'), findsOne);
    await tester.tapAt(tester.getCenter(find.byType(SwipeActions)));
    await tester.pumpAndSettle();
    expect(find.text('Invite'), findsNothing);
    expect(done, isEmpty);
    await tester.tap(find.byType(RoomRow));
    expect(done, ['open']);
  });

  testWidgets('a little springs back', (tester) async {
    await pump(tester);
    await swipe(tester, -30);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('the whole way does the first at once', (tester) async {
    await pump(tester);
    await swipe(tester, -300);
    expect(done, ['Delete']);
  });

  testWidgets('a swiped row meets the buttons in a straight line', (
    tester,
  ) async {
    BorderRadiusGeometry? corners() {
      final row = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RoomRow),
              matching: find.byType(Container),
            )
            .first,
      );
      return (row.decoration! as BoxDecoration).borderRadius;
    }

    await pump(tester);
    expect(corners(), BorderRadius.circular(Radii.button));
    await swipe(tester, 60);
    expect(corners(), BorderRadius.zero);
    // No line of the page shows between the two.
    final button = tester.getRect(
      find
          .ancestor(of: find.text('Invite'), matching: find.byType(ColoredBox))
          .first,
    );
    expect(
      button.right,
      greaterThanOrEqualTo(tester.getRect(find.byType(RoomRow)).left),
    );
    await tester.tapAt(tester.getCenter(find.byType(SwipeActions)));
    await tester.pumpAndSettle();
    expect(corners(), BorderRadius.circular(Radii.button));
  });

  testWidgets('sides swap in Urdu', (tester) async {
    await pump(tester, direction: TextDirection.rtl);
    await swipe(tester, -60);
    expect(find.text('Invite'), findsOne);
  });

  testWidgets('a screen reader gets the same actions', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    expect(
      tester.getSemantics(find.byType(SwipeActions)),
      matchesSemantics(
        label: 'Friday night. Kat. Waiting',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        customActions: const [
          CustomSemanticsAction(label: 'Invite'),
          CustomSemanticsAction(label: 'Delete'),
          CustomSemanticsAction(label: 'Leave'),
        ],
      ),
    );
    semantics.dispose();
  });
}
