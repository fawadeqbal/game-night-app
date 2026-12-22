import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/base/cloth_table.dart';

/// What the carrom board lies on: green cloth, whichever board is chosen.
class CarromTable extends StatelessWidget {
  const CarromTable({super.key});

  @override
  Widget build(BuildContext context) => const ClothTable(
    colors: CarromColors.table,
    glow: CarromColors.tableGlow,
    edge: CarromColors.tableEdge,
  );
}
