import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

enum ScoreTone {
  plain,

  /// Better than usual, such as a chain of double sixes.
  gold,

  /// Worth nothing: struck through.
  lost,

  /// Outside the game itself, such as a super over.
  extra,
}

/// `.pl`: a player in the list of scores, with their share of the best score
/// and what they made it from.
class ScoreCard extends StatelessWidget {
  const ScoreCard({
    required this.avatar,
    required this.name,
    required this.score,
    required this.detail,
    required this.share,
    this.parts = const [],
    this.isOnTurn = false,
    this.turn,
    this.isWinner = false,
    super.key,
  });

  /// 36 px.
  final Widget avatar;
  final String name;
  final int score;

  /// What they are doing, under the name.
  final String detail;

  /// Of the best score, 0 to 1.
  final double share;
  final List<(String, ScoreTone)> parts;
  final bool isOnTurn;

  /// Of their pieces. The accent without one.
  final TurnColor? turn;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isWinner
              ? Color.alphaBlend(GameColors.gold.withValues(alpha: .14), c.card)
              : c.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            width: 2,
            color: isWinner
                ? GameColors.gold
                : isOnTurn
                ? turn?.color ?? c.accent
                : c.line,
          ),
          boxShadow: isOnTurn
              ? [
                  cssShadow(
                    0,
                    6,
                    18,
                    (turn?.light ?? c.accent).withValues(alpha: .25),
                  ),
                  ...?turn?.along,
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 10,
              children: [
                ExcludeSemantics(child: avatar),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      FontSizes.base,
                      weight: GameFonts.black,
                    ).copyWith(color: c.ink),
                  ),
                ),
                Text(
                  '$score',
                  style: GameType.display(
                    FontSizes.h1L,
                    letterSpacing: 0,
                  ).copyWith(color: c.ink),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              style: GameType.body(FontSizes.label).copyWith(color: c.muted),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: SizedBox(
                height: 8,
                width: double.infinity,
                child: ColoredBox(
                  color: c.line,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: share.clamp(0, 1),
                    child: ColoredBox(
                      color: isWinner ? GameColors.gold : c.accent,
                    ),
                  ),
                ),
              ),
            ),
            if (parts.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ScoreParts(parts),
              ),
          ],
        ),
      ),
    );
  }
}

/// `.rs`: what a score was made from, each part a chip.
class ScoreParts extends StatelessWidget {
  const ScoreParts(this.parts, {super.key});

  final List<(String, ScoreTone)> parts;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 5,
    runSpacing: 5,
    children: [for (final (text, tone) in parts) _Part(text, tone)],
  );
}

/// `.rs span`: one roll or board of a score.
class _Part extends StatelessWidget {
  const _Part(this.text, this.tone);

  final String text;
  final ScoreTone tone;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (fill, ink, edge) = switch (tone) {
      ScoreTone.plain => (c.line, c.ink, null),
      ScoreTone.gold => (GameColors.gold, GameColors.goldInk, null),
      ScoreTone.lost => (null, c.bad, c.bad),
      ScoreTone.extra => (c.line, c.ink, c.accent),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(8),
        border: edge == null ? null : Border.all(color: edge, width: 1.5),
      ),
      child: Text(
        text,
        style: GameType.body(FontSizes.label, weight: GameFonts.extraBold)
            .copyWith(
              color: ink,
              decoration: tone == ScoreTone.lost
                  ? TextDecoration.lineThrough
                  : null,
              decorationColor: ink,
            ),
      ),
    );
  }
}
