import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<bool Function()> show(
    WidgetTester tester, {
    VoidCallback? onTap,
  }) async {
    var isPressed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: Scaffold(
          body: ListView(
            children: [
              Pressable(
                label: 'Go',
                onTap: onTap ?? () {},
                builder: (context, {required pressed}) {
                  isPressed = pressed;
                  return const SizedBox(height: 60, width: 200);
                },
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    return () => isPressed;
  }

  testWidgets('a button in a list looks pressed in the next picture', (
    tester,
  ) async {
    final isPressed = await show(tester);
    final finger = await tester.startGesture(const Offset(50, 30));
    await tester.pump();
    expect(isPressed(), isTrue);
    await finger.up();
    await tester.pump();
    await tester.pump();
    expect(isPressed(), isFalse);
  });

  testWidgets('a tap quicker than a picture is still seen, and works', (
    tester,
  ) async {
    var taps = 0;
    final isPressed = await show(tester, onTap: () => taps++);
    await tester.tapAt(const Offset(50, 30));
    expect(taps, 1);
    await tester.pump();
    expect(isPressed(), isTrue);
    await tester.pump();
    expect(isPressed(), isFalse);
  });

  testWidgets('scrolling lets go of it', (tester) async {
    var taps = 0;
    final isPressed = await show(tester, onTap: () => taps++);
    final finger = await tester.startGesture(const Offset(50, 50));
    await tester.pump();
    await finger.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(isPressed(), isFalse);
    await finger.up();
    await tester.pump();
    expect(taps, 0);
  });

  testWidgets('of a button in a button only the inner one goes down', (
    tester,
  ) async {
    final down = <String>{};
    Widget button(String name, Widget child) => Pressable(
      label: name,
      onTap: () {},
      builder: (context, {required pressed}) {
        if (pressed) down.add(name);
        return Padding(padding: const EdgeInsets.all(20), child: child);
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: button(
            'outer',
            button('inner', const SizedBox.square(dimension: 40)),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(Pressable).last);
    await tester.pump();
    expect(down, {'inner'});
    await tester.pump();
  });

  testWidgets('a new screen is there in under a quarter of a second', (
    tester,
  ) async {
    await show(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('b'))),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 249));
    expect(find.text('b'), findsOne);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
