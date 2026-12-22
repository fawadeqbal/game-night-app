import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:material_ui/material_ui.dart';

/// The icons of the home dock, on the current board.
@immutable
final class DockColors {
  const DockColors._(this.mint, this.chest);

  factory DockColors.of(BuildContext context) => DockColors._(
    mixOklab(GameColors.of(context).accent, GameColors.onFelt, .75),
    mixOklab(GameColors.gold, GameColors.onFelt, .9),
  );

  /// Activities and friends.
  final Color mint;
  final Color chest;
}
