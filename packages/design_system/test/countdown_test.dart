import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';

const _whole = Duration(seconds: 10);

Countdown _at(int seconds, {bool isRunning = true}) => Countdown(
  left: Duration(seconds: seconds),
  whole: _whole,
  isRunning: isRunning,
);

void main() {
  late Animation<double> share;
  var builds = 0;

  Widget show(Countdown countdown, {bool isReduced = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: isReduced),
    child: RunDown(
      countdown,
      builder: (context, left) {
        builds++;
        share = left;
        return const SizedBox();
      },
    ),
  );

  setUp(() => builds = 0);

  testWidgets('runs out on every frame, without building again', (
    tester,
  ) async {
    await tester.pumpWidget(show(_at(10)));
    var before = share.value;
    expect(before, 1);
    await tester.pump();
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(share.value, lessThan(before));
      expect(before - share.value, lessThan(.003));
      before = share.value;
    }
    expect(builds, 1);
    await tester.pump(_whole);
    expect(share.value, 0);
  });

  testWidgets('waits in place, then goes on', (tester) async {
    await tester.pumpWidget(show(_at(10, isRunning: false)));
    await tester.pump(const Duration(seconds: 3));
    expect(share.value, 1);
    await tester.pumpWidget(show(_at(10)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(share.value, closeTo(.5, .001));
  });

  testWidgets('with reduced motion moves only when told', (tester) async {
    await tester.pumpWidget(show(_at(10), isReduced: true));
    await tester.pump(const Duration(seconds: 2));
    expect(share.value, 1);
    await tester.pumpWidget(show(_at(8), isReduced: true));
    expect(share.value, .8);
  });

  test('counts whole seconds up and never leaves 0 to 1', () {
    const almost = Countdown(left: Duration(milliseconds: 3200), whole: _whole);
    expect(almost.seconds, 4);
    expect(_at(12).share, 1);
    expect(const Countdown(left: _whole, whole: Duration.zero).share, 0);
  });
}
