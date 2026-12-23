import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/base/cloth_table.dart';

/// The cloth under a Ludo board, in the colour of the player's own table.
class LudoTable extends StatelessWidget {
  const LudoTable({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return ClothTable(
      colors: [colors.felt2, colors.felt, colors.felt],
      glow: LudoColors.tableGlow,
      edge: LudoColors.tableEdge,
    );
  }

  /// What shows round a player's photo.
  static Color colorOn(GameColors colors) => colors.felt;
}
