import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/economy/gift_box.dart';
import 'package:gn_design_system/src/home/invite_banner.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.rfart`: a letter between two presents.
class GiftLetter extends StatelessWidget {
  const GiftLetter({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: Space.x2,
      children: [
        const GiftBox(size: 62),
        Transform.translate(
          offset: const Offset(0, -12),
          child: const Text(
            '💌',
            textScaler: TextScaler.noScaling,
            style: TextStyle(fontSize: 48, height: 1),
          ),
        ),
        const GiftBox(size: 50, kind: GiftBoxKind.lucky),
      ],
    ),
  );
}

/// `.rfhero`: what inviting a friend brings to both.
class ReferralHero extends StatelessWidget {
  const ReferralHero({
    required this.title,
    required this.forYou,
    required this.yours,
    required this.forThem,
    required this.theirs,
    super.key,
  });

  final String title;

  /// The words over [yours].
  final String forYou;

  /// Such as `RewardChips`.
  final Widget yours;
  final String forThem;
  final Widget theirs;

  static const double _radius = 26;

  @override
  Widget build(BuildContext context) {
    Widget words(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: GameType.body(
        FontSizes.base,
        weight: GameFonts.extraBold,
      ).copyWith(color: GameColors.onFelt),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: Shadows.soft,
      ),
      child: HeroGradient(
        radius: _radius,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.x16,
            Space.x26,
            Space.x16,
            Space.x18,
          ),
          child: Column(
            spacing: Space.x8,
            children: [
              const GiftLetter(),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GameType.display(
                    FontSizes.h1,
                    letterSpacing: 0,
                  ).copyWith(color: GameColors.onFelt),
                ),
              ),
              words(forYou),
              yours,
              words(forThem),
              theirs,
            ],
          ),
        ),
      ),
    );
  }
}

/// `.rfsteps li`: one step, and what it brings to both.
class ReferralStep extends StatelessWidget {
  const ReferralStep({
    required this.number,
    required this.title,
    required this.yourLabel,
    required this.yours,
    required this.theirLabel,
    required this.theirs,
    super.key,
  });

  final int number;
  final String title;
  final String yourLabel;
  final Widget yours;
  final String theirLabel;
  final Widget theirs;

  static const double _radius = 18;
  static const double _number = 34;
  static const _warm = Color(0xFFFF8A4C);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    Widget share(String label, Widget reward) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Space.x8),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(Space.x14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.x4,
        children: [
          Text(
            label,
            style: GameType.body(
              FontSizes.small,
              weight: GameFonts.black,
            ).copyWith(color: c.muted),
          ),
          reward,
        ],
      ),
    );
    final shares = [share(yourLabel, yours), share(theirLabel, theirs)];
    return Container(
      padding: const EdgeInsets.all(Space.x12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: Shadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          Row(
            spacing: Space.x12,
            children: [
              Container(
                width: _number,
                height: _number,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: mixOklab(c.felt2, _warm, .8),
                ),
                child: Text(
                  '$number',
                  textScaler: TextScaler.noScaling,
                  style: GameType.display(FontSizes.titleL)
                      .copyWith(color: GameColors.onFelt),
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  style: GameType.body(
                    FontSizes.base,
                    weight: GameFonts.black,
                  ).copyWith(color: c.ink),
                ),
              ),
            ],
          ),
          if (isLargeText(context))
            ...shares
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.x8,
                children: [for (final share in shares) Expanded(child: share)],
              ),
            ),
        ],
      ),
    );
  }
}

/// `.rfdots`: how far something is, step by step.
class StepTags extends StatelessWidget {
  const StepTags(this.steps, {super.key});

  /// Each step, and whether it is done.
  final List<(String, bool)> steps;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Wrap(
      spacing: Space.x6,
      runSpacing: Space.x4,
      children: [
        for (final (text, isDone) in steps)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.x8,
              vertical: Space.x2,
            ),
            decoration: BoxDecoration(
              color: isDone ? c.accentSoft : c.soft,
              borderRadius: BorderRadius.circular(Space.x18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.x4,
              children: [
                if (isDone)
                  GameIcon(
                    GameIcons.resultCheck,
                    size: 12,
                    color: c.accentText,
                  ),
                Flexible(
                  child: Text(
                    text,
                    style: GameType.body(
                      FontSizes.small,
                      weight: GameFonts.black,
                    ).copyWith(color: isDone ? c.accentText : c.muted),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
