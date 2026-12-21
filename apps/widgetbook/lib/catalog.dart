import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/entries.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The component catalog: every entry of [catalogEntries], by folder and
/// component.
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
      directories: _directories(),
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
            for (final mode in [Brightness.light, Brightness.dark])
              for (final board in Board.values)
                WidgetbookTheme(
                  name: '${board.name} ${mode.name}',
                  data: GameTheme.build(board, mode),
                ),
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

List<WidgetbookFolder> _directories() {
  final tree = <String, Map<String, List<CatalogEntry>>>{};
  for (final entry in catalogEntries) {
    tree
        .putIfAbsent(entry.folder, () => {})
        .putIfAbsent(entry.component, () => [])
        .add(entry);
  }
  return [
    for (final MapEntry(key: folder, value: components) in tree.entries)
      WidgetbookFolder(
        name: folder,
        children: [
          for (final MapEntry(key: name, value: entries) in components.entries)
            WidgetbookComponent(
              name: name,
              useCases: [
                for (final entry in entries)
                  WidgetbookUseCase(name: entry.state, builder: entry.builder),
              ],
            ),
        ],
      ),
  ];
}
