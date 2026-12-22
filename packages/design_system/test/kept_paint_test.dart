import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';

void main() {
  var drawn = 0;
  setUp(() => drawn = 0);

  Future<void> show(WidgetTester tester, List<Object> ids, {int size = 20}) =>
      tester.pumpWidget(
        Center(
          child: Column(
            children: [
              for (final id in ids)
                KeptPaint(
                  key: UniqueKey(),
                  id: ('test', id),
                  size: Size.square(size.toDouble()),
                  painter: _Counted(() => drawn++),
                ),
            ],
          ),
        ),
      );

  testWidgets('the same picture is drawn once, wherever it is', (tester) async {
    await show(tester, ['a', 'a', 'b', 'a']);
    expect(drawn, 2);
    await show(tester, ['b', 'a']);
    expect(drawn, 2);
    await show(tester, ['a'], size: 30);
    expect(drawn, 3);
  });

  testWidgets('what was not seen for long makes room', (tester) async {
    await show(tester, ['old']);
    for (var page = 0; page < 10; page++) {
      await show(tester, [for (var i = 0; i < 12; i++) (page, i)], size: 5);
    }
    drawn = 0;
    await show(tester, ['old']);
    expect(drawn, 1);
  });
}

class _Counted extends CustomPainter {
  const _Counted(this.onPaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_Counted old) => false;
}
