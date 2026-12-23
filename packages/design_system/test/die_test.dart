import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

Widget _turned(double x, double y) => SizedBox.square(
  dimension: 92,
  child: CustomPaint(painter: DiePainter(turn: dieTurn(x, y))),
);

/// The die samples in tools/tokens/extract_components.py.
final _samples = <String, Widget>{
  'die_1': const Die(value: 1),
  'die_6': const Die(value: 6),
  'die_turned': _turned(-22, 30),
  'die_corner': _turned(-35, 45),
};

const _sets = [
  (Board.classic, Brightness.light),
  (Board.arcade, Brightness.dark),
  (Board.ocean, Brightness.dark),
];

Future<void> _pump(WidgetTester tester, Widget die, {bool reduced = false}) =>
    tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: die),
        ),
      ),
    );

/// Matches a turn to within float error.
Matcher _near(Matrix4 m) => pairwiseCompare<double, double>(
  m.storage,
  (a, b) => (a - b).abs() < 1e-9,
  'within 1e-9 of',
);

void main() {
  for (final MapEntry(key: name, value: widget) in _samples.entries) {
    for (final (board, mode) in _sets) {
      testWidgets('$name on ${board.name} ${mode.name} matches the web', (
        tester,
      ) async {
        final diff = await diffAgainstWeb(
          tester,
          child: widget,
          board: board,
          mode: mode,
          size: const Size(340, 160),
          reference:
              'test/fixtures/components/${name}__${board.name}_${mode.name}.png',
        );
        expect(diff.over, lessThan(.025), reason: '$diff');
        expect(diff.mean, lessThan(4), reason: '$diff');
      });
    }
  }

  DiePainter painter(WidgetTester tester) =>
      tester
              .widget<MovingPaint>(
                find.descendant(
                  of: find.byType(Die),
                  matching: find.byType(MovingPaint),
                ),
              )
              .painter()!
          as DiePainter;

  testWidgets('a new value hops and turns to it over 1.05 s', (tester) async {
    await _pump(tester, const Die(value: 1));
    expect(painter(tester).turn.storage, _near(dieTurn(0, 0)));
    await _pump(tester, const Die(value: 3));
    await tester.pump(const Duration(milliseconds: 262));
    expect(painter(tester).hop, lessThan(-60));
    await tester.pumpAndSettle();
    expect(painter(tester).hop, 0);
    expect(painter(tester).turn.storage, _near(dieTurn(720, 1080 - 90)));
    expect(find.bySemanticsLabel('3'), findsOneWidget);
  });

  testWidgets('it tumbles while rolling and lands on the result', (
    tester,
  ) async {
    await _pump(tester, const Die(value: 2));
    await _pump(tester, const Die(value: 2, rolling: true));
    await tester.pump(const Duration(milliseconds: 125));
    expect(painter(tester).turn.storage, _near(dieTurn(0, 180, 45)));
    await _pump(tester, const Die(value: 5));
    await tester.pumpAndSettle();
    expect(painter(tester).turn.storage, _near(dieTurn(90 + 720, 1080)));
    expect(painter(tester).lucky, isFalse);
  });

  testWidgets('with reduced motion it shows the result at once', (
    tester,
  ) async {
    await _pump(tester, const Die(value: 1), reduced: true);
    await _pump(tester, const Die(value: 6, rolling: true), reduced: true);
    expect(tester.hasRunningAnimations, isFalse);
    await _pump(tester, const Die(value: 6), reduced: true);
    await tester.pump();
    expect(painter(tester).turn.storage, _near(dieTurn(720, 180 + 1080)));
    expect(painter(tester).lucky, isTrue);
  });
}
