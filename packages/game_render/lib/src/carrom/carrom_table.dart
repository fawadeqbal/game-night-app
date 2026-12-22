import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/base/cloth_table.dart';

/// What the carrom board lies on: green cloth, or a premium board's colours.
class CarromTable extends StatelessWidget {
  const CarromTable({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return ClothTable(
      colors: colors.board.table == null
          ? CarromColors.table
          : [colors.felt2, colors.felt, colors.felt],
      glow: CarromColors.tableGlow,
      edge: CarromColors.tableEdge,
    );
  }

  /// What shows round it.
  static Color gapOn(GameColors colors) =>
      colors.board.table == null ? CarromColors.tableGap : colors.felt;
}
