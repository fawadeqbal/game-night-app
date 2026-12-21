import 'package:gn_widgetbook/use_cases/radii.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The component catalog. Each design_system or game_render component adds a
/// folder here with one use case per state (F2 onwards).
///
/// The app shell and themes come from `material_ui`, like the game app, so a
/// component looks here exactly as it does in the game.
class GameNightWidgetbook extends StatelessWidget {
  const GameNightWidgetbook({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      appBuilder: (context, child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: child),
      ),
      directories: [
        WidgetbookFolder(
          name: 'Tokens',
          children: [
            WidgetbookComponent(
              name: 'Radii',
              useCases: [
                WidgetbookUseCase(name: 'All radii', builder: radiiUseCase),
              ],
            ),
          ],
        ),
      ],
      addons: [
        ViewportAddon([
          // Reference shot sizes (test/reference): base, small, large.
          const ViewportData(
            name: 'Base 390×844',
            width: 390,
            height: 844,
            pixelRatio: 3,
            platform: TargetPlatform.iOS,
          ),
          const ViewportData(
            name: 'Small 375×667',
            width: 375,
            height: 667,
            pixelRatio: 2,
            platform: TargetPlatform.iOS,
          ),
          const ViewportData(
            name: 'Large 412×915',
            width: 412,
            height: 915,
            pixelRatio: 2.625,
            platform: TargetPlatform.android,
          ),
        ]),
        ThemeAddon<ThemeData>(
          themeBuilder: (context, theme, child) =>
              Theme(data: theme, child: child),
          themes: [
            WidgetbookTheme(name: 'Light', data: ThemeData.light()),
            WidgetbookTheme(name: 'Dark', data: ThemeData.dark()),
          ],
        ),
        TextScaleAddon(min: 1, max: 2),
        LocalizationAddon(
          locales: const [Locale('en'), Locale('ur')],
          localizationsDelegates: const [],
        ),
      ],
    );
  }
}
