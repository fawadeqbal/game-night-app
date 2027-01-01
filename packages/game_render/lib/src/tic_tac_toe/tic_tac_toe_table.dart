import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/base/cloth_table.dart';

/// What the slate lies on: the felt of the board the player chose.
class TicTacToeTable extends StatelessWidget {
  const TicTacToeTable({super.key});

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return ClothTable(
      colors: [c.felt, c.felt2, TicTacToeColors.tableEnd],
      glow: TicTacToeColors.tableGlow,
      edge: TicTacToeColors.tableEdge,
    );
  }
}
