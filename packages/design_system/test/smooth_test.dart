import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {bool isLight = false}) => MaterialApp(
  theme: GameTheme.build(Board.classic, Brightness.light),
  home: Graphics(isLight: isLight, child: child),
);

DiePainter _die(WidgetTester tester) =>
    tester
            .widget<MovingPaint>(
              find.descendant(
                of: find.byType(Die),
                matching: find.byType(MovingPaint),
              ),
            )
            .painter()!
        as DiePainter;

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

  testWidgets('the top bar blurs nothing', (tester) async {
    await tester.pumpWidget(
      _app(GamePage(title: 'Page', onBack: () {}, child: const Text('Text'))),
    );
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

  testWidgets('scrolling a page draws nothing on it again', (tester) async {
    var drawn = 0;
    await tester.pumpWidget(
      _app(
        GamePage(
          title: 'Page',
          onBack: () {},
          child: SizedBox(
            height: 3000,
            child: CustomPaint(painter: _Counting(() => drawn++)),
          ),
        ),
      ),
    );
    final before = drawn;
    await tester.drag(find.byType(GamePage), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(drawn, before);
  });

  testWidgets('a page opens with what is seen, and has the rest right after', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: const SizedBox(),
      ),
    );
    unawaited(
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => SingleChildScrollView(
            child: LongColumn.page(
              children: [
                for (var at = 0; at < 30; at++)
                  SizedBox(height: 200, child: Text('Part $at')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    for (var at = 0; at < 6; at++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Part 2'), findsOneWidget);
    expect(find.text('Part 10'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Part 29'), findsOneWidget);
  });

  testWidgets('where less is drawn, what waits for the player stands still', (
    tester,
  ) async {
    Widget waiting({required bool isLight}) => _app(
      const SingleChildScrollView(
        child: Column(
          children: [
            IdleDie(size: 60),
            DailyCard(title: 'Day', detail: '', done: 2, action: SizedBox()),
          ],
        ),
      ),
      isLight: isLight,
    );
    await tester.pumpWidget(waiting(isLight: false));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(waiting(isLight: true));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a page inside a part of another begins with one part', (
    tester,
  ) async {
    Widget part(String name) => SizedBox(height: 100, child: Text(name));
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: LongColumn.page(
            children: [
              part('Outer 0'),
              LongColumn.page(
                children: [for (var at = 0; at < 6; at++) part('Inner $at')],
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Inner 0'), findsOneWidget);
    expect(find.text('Inner 1'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Inner 5'), findsOneWidget);
  });

  testWidgets('where pictures are slow to make, they come after the page', (
    tester,
  ) async {
    ui.Image draw() {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawPaint(Paint());
      return recorder.endRecording().toImageSync(1, 1);
    }

    final kept = KeptPictures(isSlow: true);
    var told = 0;
    kept.addListener(() => told++);
    expect(kept.of('a', draw), isNull);
    expect(kept.of('b', draw), isNull);
    await tester.pump(const Duration(milliseconds: 500));
    expect(told, 0);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(told, 1);
    expect(kept.of('a', draw), isNotNull);
    expect(kept.of('b', draw), isNotNull);
    expect(KeptPictures(isSlow: false).of('a', draw), isNotNull);
  });

  testWidgets('dice that turn by themselves draw nothing around them again', (
    tester,
  ) async {
    var drawn = 0;
    await tester.pumpWidget(
      _app(
        LayoutBuilder(
          builder: (_, _) => CustomPaint(
            painter: _Counting(() => drawn++),
            child: const Center(child: IdleDie(size: 60)),
          ),
        ),
      ),
    );
    final before = drawn;
    for (var at = 0; at < 5; at++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(drawn, before);
  });
}

class _Counting extends CustomPainter {
  const _Counting(this.onPaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_Counting old) => false;
}
