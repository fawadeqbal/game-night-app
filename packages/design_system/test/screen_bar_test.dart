import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(loadGameFonts);

  /// How large the title is drawn, and if it was cut.
  Future<(double, bool)> titleAt(
    WidgetTester tester,
    String title, {
    double text = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: text,
          child: child!,
        ),
        home: Material(
          child: Align(
            alignment: Alignment.topCenter,
            child: ScreenBar(
              title: title,
              onBack: () {},
              actions: const [SizedBox(width: 120, height: 40)],
            ),
          ),
        ),
      ),
    );
    final line = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(title), matching: find.byType(RichText)),
    );
    return (tester.getRect(find.text(title)).height, line.didExceedMaxLines);
  }

  testWidgets('a title that has room grows with the text', (tester) async {
    final (usual, _) = await titleAt(tester, 'Shop');
    final (large, isCut) = await titleAt(tester, 'Shop', text: 2);
    expect(large, greaterThan(usual * 1.5));
    expect(isCut, isFalse);
  });

  testWidgets('one with too little room gets smaller, not cut', (tester) async {
    final (usual, _) = await titleAt(tester, 'Inventory');
    final (large, isCut) = await titleAt(tester, 'Inventory', text: 2);
    expect(isCut, isFalse);
    expect(large, greaterThanOrEqualTo(usual));
  });

  testWidgets('a very long one is cut at its usual size', (tester) async {
    const title = 'The Saturday night championship of champions';
    final (usual, isCut) = await titleAt(tester, title);
    expect(isCut, isTrue);
    final (large, _) = await titleAt(tester, title, text: 2);
    expect(large, closeTo(usual, 1.5));
  });
}
