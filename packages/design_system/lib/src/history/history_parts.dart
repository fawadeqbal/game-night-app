import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// How a finished game went for the one it is about.
enum GameMark {
  win(Color(0xFF1D8A4A), GameColors.onFelt),
  draw(GameColors.gold, GameColors.goldInk),
  loss(Color(0xFFC93A35), GameColors.onFelt);

  const GameMark(this.fill, this.ink);

  final Color fill;
  final Color ink;
}

/// A number and what it counts. The one that [isBest] is gold.
typedef Stat = ({String value, String label, bool isBest});

/// `.kpis`: a few numbers side by side.
class StatCards extends StatelessWidget {
  const StatCards(this.stats, {super.key});

  final List<Stat> stats;

  @override
  Widget build(BuildContext context) {
    final perRow = isLargeText(context) ? 2 : stats.length;
    return Column(
      spacing: Space.x8,
      children: [
        for (var at = 0; at < stats.length; at += perRow)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x8,
              children: [
                for (final stat in stats.skip(at).take(perRow))
                  Expanded(child: _StatCard(stat)),
              ],
            ),
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.stat);

  final Stat stat;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (fill, ink, note) = stat.isBest
        ? (GameColors.gold, GameColors.goldInk, GameColors.goldInk)
        : (c.card, c.ink, c.muted);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x6,
          vertical: Space.x10,
        ),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(Radii.button),
          boxShadow: [cssShadow(0, 10, 24, const Color(0x38000000))],
        ),
        child: Column(
          children: [
            FittedBox(
              child: Text(
                stat.value,
                style: GameType.display(26).copyWith(color: ink, height: 1.1),
              ),
            ),
            Text(
              stat.label,
              textAlign: TextAlign.center,
              style: GameType.body(
                FontSizes.small,
                weight: GameFonts.extraBold,
              ).copyWith(color: note, height: 1.15),
            ),
          ],
        ),
      ),
    );
  }
}

/// `.mhform`: how the last games went, the newest first.
class FormStrip extends StatelessWidget {
  const FormStrip({
    required this.label,
    required this.marks,
    required this.spokenLabel,
    super.key,
  });

  final String label;

  /// With the letter each shows.
  final List<(GameMark, String)> marks;

  /// Read out instead of the letters.
  final String spokenLabel;

  static const double _mark = 24;
  static const double _radius = 7;

  @override
  Widget build(BuildContext context) => Semantics(
    label: spokenLabel,
    excludeSemantics: true,
    child: Wrap(
      spacing: Space.x6,
      runSpacing: Space.x6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: Space.x4),
          child: Text(
            label,
            style: GameType.body(
              FontSizes.label,
              weight: GameFonts.black,
            ).copyWith(color: GameColors.onFelt),
          ),
        ),
        for (final (mark, letter) in marks)
          Container(
            constraints: const BoxConstraints(
              minWidth: _mark,
              minHeight: _mark,
            ),
            decoration: BoxDecoration(
              color: mark.fill,
              borderRadius: BorderRadius.circular(_radius),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                letter,
                style: GameType.body(
                  FontSizes.small,
                  weight: GameFonts.black,
                  height: 1,
                ).copyWith(color: mark.ink),
              ),
            ),
          ),
      ],
    ),
  );
}
