import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {bool isLight = false}) => MaterialApp(
  theme: GameTheme.build(Board.classic, Brightness.light),
  home: Graphics(isLight: isLight, child: child),
);

DiePainter _die(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(of: find.byType(Die), matching: find.byType(CustomPaint)),
    )
    .map((paint) => paint.painter)
    .whereType<DiePainter>()
    .single;

/// How far two turns are apart, over all numbers of the matrix.
double _apart(Matrix4 a, Matrix4 b) =>
    [for (var at = 0; at < 16; at++) (a.storage[at] - b.storage[at]).abs()]
        .reduce((a, b) => a > b ? a : b);

void main() {
  testWidgets('a die never jumps between lying, tumbling and landing', (
    tester,
  ) async {
    Widget die({required int value, bool isRolling = false}) => _app(
      Center(
        child: Die(value: value, rolling: isRolling),
      ),
    );
    await tester.pumpWidget(die(value: 5));
    var last = _die(tester).turn;
    Future<void> step(Duration time) async {
      await tester.pump(time);
      final now = _die(tester).turn;
      expect(_apart(last, now), lessThan(.2));
      last = now;
    }

    const moment = Duration(milliseconds: 2);
    await tester.pumpWidget(die(value: 5, isRolling: true));
    await step(Duration.zero);
    // Over the end of its round as well.
    for (var at = 0; at < 620; at++) {
      await step(moment);
    }
    await tester.pumpWidget(die(value: 3));
    await step(Duration.zero);
    for (var at = 0; at < 530; at++) {
      await step(moment);
    }
    expect(_apart(last, dieTurn(0, -90)), lessThan(.001));
  });

  testWidgets('a die goes on landing when it can be tapped again', (
    tester,
  ) async {
    Widget button({required int value, required bool isLive, int id = 1}) =>
        _app(
          Center(
            child: DieButton(
              label: 'Roll',
              value: value,
              size: 80,
              throwId: id,
              onPressed: isLive ? () {} : null,
            ),
          ),
        );
    await tester.pumpWidget(button(value: 2, isLive: false));
    await tester.pumpWidget(button(value: 6, isLive: false, id: 2));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_die(tester).hop, lessThan(0));
    await tester.pumpWidget(button(value: 6, isLive: true, id: 2));
    expect(_die(tester).hop, lessThan(0));
  });

  testWidgets('with less to draw nothing that is only pretty moves', (
    tester,
  ) async {
    const pretty = Center(child: IdleDie(size: 64));
    await tester.pumpWidget(_app(pretty));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(_app(pretty, isLight: true));
    // Would never end if something still moved.
    await tester.pumpAndSettle();
  });

  testWidgets('the top bar is plain with less to draw', (tester) async {
    Widget page({required bool isLight}) => _app(
      GamePage(title: 'Page', onBack: () {}, child: const Text('Text')),
      isLight: isLight,
    );
    await tester.pumpWidget(page(isLight: false));
    expect(find.byType(BackdropFilter), findsOneWidget);
    await tester.pumpWidget(page(isLight: true));
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('a long column makes its lines as they come near', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: LongColumn(
            count: 200,
            builder: (_, at) => SizedBox(height: 60, child: Text('Line $at')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Line 0'), findsOneWidget);
    expect(find.text('Line 199'), findsNothing);
    for (var at = 0; at < 40; at++) {
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('Line 199'), findsOneWidget);
  });
}
