import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:gn_widgetbook/entries.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _show(
  WidgetTester tester,
  CatalogEntry entry, {
  Board board = Board.classic,
  Brightness mode = Brightness.light,
  double textScale = 1,
  double? height,
}) async {
  tester.view
    ..physicalSize = Size(390, height ?? entry.height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: GameTheme.build(board, mode),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: true,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Scaffold(body: Builder(builder: entry.builder)),
    ),
  );
  await tester.pumpAndSettle();
}

/// The quality bar of the plan's section 1d, on every catalog entry.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  for (final entry in catalogEntries) {
    testWidgets('${entry.slug}: tap targets are big enough and named', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _show(tester, entry);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('${entry.slug}: nothing overflows at 200% text', (
      tester,
    ) async {
      await _show(tester, entry, textScale: 2, height: 844);
      expect(tester.takeException(), isNull);
    });

    testWidgets('${entry.slug}: text stands out on every board', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final failures = <String>[];
      for (final board in Board.values) {
        for (final mode in Brightness.values) {
          await _show(tester, entry, board: board, mode: mode);
          final result = await textContrastGuideline.evaluate(tester);
          if (!result.passed) {
            failures.add('${board.name} ${mode.name}: ${result.reason}');
          }
        }
      }
      expect(failures, isEmpty);
      handle.dispose();
    });
  }
}
