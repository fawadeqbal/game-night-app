import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/results/count_up.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:material_ui/material_ui.dart';

/// `.potw`: where the pot went, under the podium. Gold when this player won
/// some of it.
class PotNote extends StatelessWidget {
  const PotNote({
    required this.coins,
    required this.label,
    this.isMine = false,
    super.key,
  });

  final int coins;

  /// Such as "You won the pot".
  final String label;
  final bool isMine;

  /// A pot's own gold, wherever it is shown.
  static const gold = [Color(0xFFFFE08A), GameColors.gold, Color(0xFFF0A92A)];
  static const goldInk = Color(0xFF3A2206);
  static const _glow = Color(0x73FFC94D);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final ink = isMine ? goldInk : c.ink;
    final style = GameType.display(
      24,
      letterSpacing: 0,
    ).copyWith(height: 1.1, color: ink);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 18, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: isMine ? null : mixSrgb(GameColors.gold, c.card, .22),
          gradient: isMine
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: gold,
                  stops: [0, .55, 1],
                )
              : null,
          boxShadow: isMine
              ? [
                  cssShadow(0, 4, 0, GameColors.goldEdge),
                  cssShadow(0, 0, 24, _glow),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.x10,
          children: [
            const CoinIcon(size: 34),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isMine)
                    CountUp(
                      coins,
                      format: (now) => '+${formatShort(now)}',
                      style: style,
                    )
                  else
                    Text(formatShort(coins), style: style),
                  Text(
                    label,
                    style: GameType.body(
                      12.5,
                      weight: GameFonts.extraBold,
                      height: 1.2,
                    ).copyWith(color: ink.withValues(alpha: .85)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
