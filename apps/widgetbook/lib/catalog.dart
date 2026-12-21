import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/buttons.dart';
import 'package:gn_widgetbook/use_cases/game.dart';
import 'package:gn_widgetbook/use_cases/radii.dart';
import 'package:gn_widgetbook/use_cases/results.dart';
import 'package:gn_widgetbook/use_cases/surfaces.dart';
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
          name: 'Buttons',
          children: [
            WidgetbookComponent(
              name: 'GameButton',
              useCases: [
                WidgetbookUseCase(
                  name: 'All kinds',
                  builder: gameButtonsUseCase,
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'BigButton',
              useCases: [
                WidgetbookUseCase(
                  name: 'All kinds',
                  builder: bigButtonsUseCase,
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Game',
          children: [
            for (final (name, builder) in [
              ('GameFrame', gameFrameUseCase),
              ('TableCard and SwipePager', tablesUseCase),
            ])
              WidgetbookComponent(
                name: name,
                useCases: [
                  WidgetbookUseCase(name: 'Default', builder: builder),
                ],
              ),
          ],
        ),
        WidgetbookFolder(
          name: 'Results',
          children: [
            WidgetbookComponent(
              name: 'Results screen',
              useCases: [
                for (final tone in ResultTone.values)
                  WidgetbookUseCase(
                    name: tone.name,
                    builder: (context) => resultsUseCase(context, tone),
                  ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Surfaces',
          children: [
            for (final (name, builder) in [
              ('GameCard', cardUseCase),
              ('GameSheet', sheetUseCase),
              ('ToastCard', toastsUseCase),
              ('MenuTile and TopBar', tilesUseCase),
            ])
              WidgetbookComponent(
                name: name,
                useCases: [
                  WidgetbookUseCase(name: 'Default', builder: builder),
                ],
              ),
          ],
        ),
        WidgetbookFolder(
          name: 'Tokens',
          children: [
            WidgetbookComponent(
              name: 'Felt',
              useCases: [
                WidgetbookUseCase(
                  name: 'Table background',
                  builder: (context) => const SizedBox.expand(child: Felt()),
                ),
              ],
            ),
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
