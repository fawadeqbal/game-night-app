import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/base/cloth_table.dart';

/// What the cards lie on: the felt of the board the player chose.
class FeltTable extends StatelessWidget {
  const FeltTable({super.key});

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return ClothTable(
      colors: [c.felt2, c.felt, CardColors.tableEnd],
      glow: CardColors.tableGlow,
      edge: CardColors.tableEdge,
    );
  }
}
