import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/catalog.dart';
import 'package:gn_widgetbook/use_cases/radii.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the radii use case shows every token', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: const Scaffold(body: Builder(builder: radiiUseCase)),
      ),
    );
    for (final name in ['pill', 'sheet', 'card', 'button', 'chip']) {
      expect(find.textContaining(name), findsWidgets);
    }
  });

  testWidgets('the catalog opens and lists the tokens', (tester) async {
    tester.view.physicalSize = const Size(1400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GameNightWidgetbook());
    await tester.pumpAndSettle();
    expect(find.text('Tokens'), findsWidgets);
  });
}
