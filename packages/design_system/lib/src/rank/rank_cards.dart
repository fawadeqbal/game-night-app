import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/rank/tier.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.rkcard`: the player's tier, how far the next one is and what the season
/// pays so far.
class RankCard extends StatelessWidget {
  const RankCard({
    required this.look,
    required this.tier,
    required this.season,
    required this.timeLeft,
    required this.points,
    required this.progress,
    required this.next,
    this.reward,
    super.key,
  });

  final TierLook look;

  /// The tier's name.
  final String tier;
  final String season;

  /// Until the season ends, such as a [SoftPill].
  final Widget timeLeft;
  final String points;

  /// Into the tier, 0 to 1.
  final double progress;

  /// What it takes to get to the next tier.
  final String next;

  /// What the season pays, or what is still needed for it.
  final Widget? reward;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final small = GameType.body(
      FontSizes.label,
      weight: GameFonts.extraBold,
      height: 1.3,
    ).copyWith(color: c.muted);
    return MergeSemantics(
      child: GameCard(
        child: Row(
          spacing: Space.x16,
          children: [
            TierEmblem(look, size: (width * .2).clamp(64, 96)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.x4,
                children: [
                  Wrap(
                    spacing: Space.x8,
                    runSpacing: Space.x4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(season, style: small),
                      timeLeft,
                    ],
                  ),
                  Text(
                    tier,
                    style: GameType.display((width * .08).clamp(26, 34))
                        .copyWith(color: c.ink, height: 1),
                  ),
                  Text(
                    points,
                    style: GameType.body(
                      FontSizes.base,
                      weight: GameFonts.black,
                    ).copyWith(color: c.ink),
                  ),
                  XpBar.onCard(progress: progress),
                  Text(next, style: small),
                  if (reward case final reward?)
                    DefaultTextStyle.merge(
                      style: small.copyWith(color: c.accentText),
                      child: reward,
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

/// `.seah`: a month of ranked games, and how the player does in it.
class SeasonCard extends StatelessWidget {
  const SeasonCard({
    required this.look,
    required this.tier,
    required this.season,
    required this.timeLeft,
    required this.standing,
    required this.note,
    required this.action,
    super.key,
  });

  final TierLook look;
  final String tier;
  final String season;
  final Widget timeLeft;

  /// The points and the place.
  final String standing;

  /// How points are won.
  final String note;

  /// A compact button.
  final Widget action;

  static const double _emblem = 46;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.x8,
            runSpacing: Space.x4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  season,
                  style: GameType.display(
                    (MediaQuery.sizeOf(context).width * .065).clamp(22, 28),
                  ).copyWith(color: c.ink, height: 1.1),
                ),
              ),
              timeLeft,
            ],
          ),
          Row(
            spacing: Space.x10,
            children: [
              TierEmblem(look, size: _emblem),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tier,
                      style: GameType.display(FontSizes.h2)
                          .copyWith(color: c.ink, height: 1.2),
                    ),
                    Text(
                      standing,
                      style: GameType.body(
                        FontSizes.label,
                        weight: GameFonts.extraBold,
                        height: 1.2,
                      ).copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              if (!isLargeText(context)) action,
            ],
          ),
          if (isLargeText(context)) action,
          Text(
            note,
            style: GameType.body(FontSizes.body).copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}

/// `.rkleft`: a few words on a soft pill, such as "13 days left".
class SoftPill extends StatelessWidget {
  const SoftPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x10,
        vertical: Space.x2,
      ),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: GameType.body(
          FontSizes.small,
          weight: GameFonts.black,
        ).copyWith(color: c.ink),
      ),
    );
  }
}

/// `.rwlad li`: a tier and what a season in it pays.
class TierReward extends StatelessWidget {
  const TierReward({
    required this.look,
    required this.tier,
    required this.from,
    required this.reward,
    this.isMine = false,
    super.key,
  });

  final TierLook look;
  final String tier;

  /// The points it starts at.
  final String from;
  final Widget reward;

  /// The player is in it now.
  final bool isMine;

  static const double _emblem = 40;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final amount = DefaultTextStyle.merge(
      style: GameType.body(
        FontSizes.base,
        weight: GameFonts.black,
      ).copyWith(color: c.ink),
      child: reward,
    );
    return MergeSemantics(
      child: PickedBox(
        isPicked: isMine,
        color: c.soft,
        child: Row(
          spacing: Space.x10,
          children: [
            TierEmblem(look, size: _emblem),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tier,
                    style: GameType.body(
                      FontSizes.base,
                      weight: GameFonts.bold,
                    ).copyWith(color: c.ink),
                  ),
                  Text(
                    from,
                    style: GameType.body(
                      FontSizes.label,
                      weight: GameFonts.bold,
                    ).copyWith(color: c.muted),
                  ),
                  if (isLargeText(context)) amount,
                ],
              ),
            ),
            if (!isLargeText(context)) amount,
          ],
        ),
      ),
    );
  }
}

/// A row of a list, with an accent outline when it is the player's own.
class PickedBox extends StatelessWidget {
  const PickedBox({
    required this.isPicked,
    required this.color,
    required this.child,
    super.key,
  });

  final bool isPicked;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Radii.button);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x12,
        vertical: Space.x8,
      ),
      decoration: BoxDecoration(color: color, borderRadius: radius),
      foregroundDecoration: isPicked
          ? BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: GameColors.of(context).accent,
                width: 2,
              ),
            )
          : null,
      child: child,
    );
  }
}
