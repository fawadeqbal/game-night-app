import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(loadFonts);

  const speeds = {1: 'Slow', 2: 'Medium', 3: 'Fast'};
  final done = <Object>[];
  setUp(done.clear);

  Future<void> show(WidgetTester tester, Widget child, {double width = 358}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(width: width, height: 72, child: child),
          ),
        ),
      );

  Widget bar({bool isPaused = false}) => ReplayBar(
    played: 9,
    total: 26,
    isPaused: isPaused,
    words: (
      progress: 'Moves played',
      restart: 'From the start',
      play: 'Play',
      pause: 'Pause',
    ),
    speeds: speeds,
    speed: 2,
    onSpeed: done.add,
    onToggle: () => done.add('toggle'),
    onRestart: () => done.add('restart'),
  );

  testWidgets('a screen reader can run a replay', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, bar());
    for (final label in ['From the start', 'Pause', 'Fast']) {
      await tester.tap(find.bySemanticsLabel(label));
    }
    expect(done, ['restart', 'toggle', 3]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Medium')),
      isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Moves played')).value,
      '9/26',
    );
    await show(tester, bar(isPaused: true));
    expect(find.bySemanticsLabel('Play'), findsOne);
    semantics.dispose();
  });

  testWidgets('it all fits on the narrowest phone', (tester) async {
    await show(tester, bar(), width: 296);
    expect(tester.takeException(), isNull);
    expect(find.text('9/26').evaluate().length, lessThan(2));
  });

  testWidgets('movement follows the pace above it', (tester) async {
    late Motion motion;
    await tester.pumpWidget(
      MotionPace(
        pace: .5,
        child: Builder(
          builder: (context) {
            motion = Motion.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(motion.turn, Motion.full.turn * .5);
    expect(
      motion.paced(const Duration(seconds: 2)),
      const Duration(seconds: 1),
    );
  });
}
