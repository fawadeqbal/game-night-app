import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/results/pot_note.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:material_ui/material_ui.dart';

/// `.rpot`: what is in the pot, in a game's row of chips.
class PotPill extends StatelessWidget {
  const PotPill({required this.coins, required this.label, super.key});

  final int coins;

  /// "Pot"
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label ${formatShort(coins)}',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 10, 0),
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: PotNote.gold,
          stops: [0, .55, 1],
        ),
        shadows: [cssShadow(0, 2, 0, GameColors.goldEdge)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x4,
        children: [
          const CoinIcon(),
          Text(
            label,
            style: GameType.body(
              FontSizes.small,
              weight: GameFonts.black,
            ).copyWith(color: PotNote.goldInk),
          ),
          Text(
            formatShort(coins),
            style: GameType.display(
              FontSizes.body,
              letterSpacing: 0,
            ).copyWith(color: PotNote.goldInk, height: 1.5),
          ),
        ],
      ),
    ),
  );
}
