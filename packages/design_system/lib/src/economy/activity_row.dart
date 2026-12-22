import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/economy/offer_row.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.act`: something to do for a reward, and how far it is.
class ActivityRow extends StatelessWidget {
  const ActivityRow({
    required this.emoji,
    required this.title,
    required this.share,
    required this.reward,
    required this.status,
    this.action,
    this.tiers,
    super.key,
  });

  final String emoji;
  final String title;

  /// From 0 to 1.
  final double share;

  /// Such as `RewardChips`.
  final Widget reward;

  /// How far it is, such as "3/10", or that it was claimed.
  final String status;

  /// Collects it. Null while it isn't done, and once it was collected.
  final Widget? action;

  /// Such as [TierDots].
  final Widget? tiers;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    final isDone = share >= 1;
    return OfferRow(
      emoji: emoji,
      title: title,
      isReady: action != null,
      action: action ?? _Status(status, isDone: isDone),
      actionWidth: action == null ? 64 : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.x6,
        children: [
          ?tiers,
          ExcludeSemantics(
            child: XpBar.onCard(
              progress: share,
              gold: action != null,
              height: 8,
            ),
          ),
          reward,
        ],
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status(this.text, {required this.isDone});

  final String text;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final color = isDone ? c.accentText : c.muted;
    final children = [
      GameIcon(
        isDone ? GameIcons.resultCheck : GameIcons.ecoicLock,
        size: 20,
        color: color,
      ),
      Text(
        text,
        textAlign: TextAlign.center,
        style: GameType.body(
          FontSizes.small,
          weight: GameFonts.black,
        ).copyWith(color: color),
      ),
    ];
    return isLargeText(context)
        ? Wrap(
            spacing: Space.x6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          )
        : Column(mainAxisSize: MainAxisSize.min, children: children);
  }
}

/// `.tiers`: the steps of a milestone, those done and the one that is on.
class TierDots extends StatelessWidget {
  const TierDots({
    required this.count,
    required this.done,
    required this.label,
    super.key,
  });

  final int count;
  final int done;

  /// Such as "Tier 2 of 5".
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Wrap(
      spacing: Space.x4,
      runSpacing: Space.x4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: 14,
            height: 6,
            decoration: BoxDecoration(
              color: i < done
                  ? c.accent
                  : i == done
                  ? GameColors.gold
                  : c.line,
              borderRadius: BorderRadius.circular(Space.x4),
            ),
          ),
        const SizedBox(width: Space.x2),
        Text(
          label,
          style: GameType.body(
            FontSizes.label,
            weight: GameFonts.extraBold,
          ).copyWith(color: c.muted),
        ),
      ],
    );
  }
}
