import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:gn_design_system/src/color/board_palette.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/theme/page_motion.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the app theme for a board and mode. Every screen, Widgetbook and
/// golden test goes through here, so they all carry the same tokens.
abstract final class GameTheme {
  static final _built = <(Board, Brightness), ThemeData>{};

  static ThemeData build(Board board, Brightness mode) =>
      _built[(board, mode)] ??= _build(board, mode);

  static ThemeData _build(Board board, Brightness mode) {
    final colors = GameColors.resolve(board, mode);
    return ThemeData(
      brightness: mode,
      scaffoldBackgroundColor: colors.felt,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: colors.accent,
            brightness: mode,
          ).copyWith(
            primary: colors.accent,
            onPrimary: colors.accentInk,
            error: colors.bad,
          ),
      fontFamily: GameFonts.body,
      package: GameFonts.package,
      textTheme: GameType.textTheme(colors.ink),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            // The iPhone app has the swipe from the edge. In a browser that
            // swipe is the browser's own.
            platform: platform == TargetPlatform.iOS && !kIsWeb
                ? const CupertinoPageTransitionsBuilder()
                : const PageMotion(),
        },
      ),
      extensions: [colors],
    );
  }
}
