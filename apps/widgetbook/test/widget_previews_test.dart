import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:gn_widgetbook/use_cases/phone_widgets.dart';
import 'package:material_ui/material_ui.dart';

/// The pictures in the phone's list of widgets, straight into the Android
/// app. After a change to a widget, make them again:
/// `flutter test --update-goldens test/widget_previews_test.dart`.
void main() {
  const folder = '../../game/android/app/src/main/res/drawable-nodpi';
  const scale = 1.5;

  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  for (final MapEntry(key: name, value: (size, widget))
      in phoneWidgetPreviews.entries) {
    testWidgets('the preview of $name', (tester) async {
      tester.view
        ..physicalSize = size.size * scale
        ..devicePixelRatio = scale;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: GameTheme.build(Board.classic, Brightness.light),
          home: Material(
            type: MaterialType.transparency,
            child: RepaintBoundary(child: widget),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byWidget(widget),
        matchesGoldenFile('$folder/widget_$name.png'),
      );
    });
  }
}
