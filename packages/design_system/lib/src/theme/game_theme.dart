import 'package:gn_design_system/src/color/board_palette.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the app theme for a board and mode. Every screen, Widgetbook and
/// golden test goes through here, so they all carry the same tokens.
/// Typography joins in F2.3.
abstract final class GameTheme {
  static ThemeData build(Board board, Brightness mode) {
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
      extensions: [colors],
    );
  }
}
