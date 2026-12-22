import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// `.card h2`: what a card is about.
class CardTitle extends StatelessWidget {
  const CardTitle(this.text, {this.textAlign, super.key});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.x6),
    child: Semantics(
      header: true,
      child: Text(
        text,
        textAlign: textAlign,
        style: GameType.display(
          (MediaQuery.sizeOf(context).width * .04).clamp(28, 40),
        ).copyWith(color: GameColors.of(context).ink),
      ),
    ),
  );
}

/// `.lead`: the sentence under a title.
class Lead extends StatelessWidget {
  const Lead(this.text, {this.textAlign, super.key});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.x16),
    child: Text(
      text,
      textAlign: textAlign,
      style: GameType.body(FontSizes.base)
          .copyWith(color: GameColors.of(context).muted),
    ),
  );
}

/// `.upcols h4`: a small heading over a list.
class ListHeading extends StatelessWidget {
  const ListHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: text,
    excludeSemantics: true,
    child: Text(
      text.toUpperCase(),
      style: GameType.body(FontSizes.label, weight: GameFonts.bold).copyWith(
        color: GameColors.of(context).muted,
        letterSpacing: FontSizes.label * .06,
      ),
    ),
  );
}

/// `.gperks`: what something brings, a tick or a star in front of each line.
class PerkList extends StatelessWidget {
  const PerkList(
    this.perks, {
    this.isNew = false,
    this.dense = false,
    super.key,
  });

  final List<String> perks;

  /// Stars, for what the player doesn't have yet (`.un`).
  final bool isNew;

  /// The smaller list in two columns (`.upcols .gperks`).
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final style = GameType.body(
      dense ? FontSizes.body : FontSizes.base,
      weight: GameFonts.bold,
    );
    return Column(
      spacing: dense ? Space.x4 : Space.x6,
      children: [
        for (final perk in perks)
          Row(
            spacing: Space.x8,
            children: [
              ExcludeSemantics(
                child: GameIcon(
                  isNew ? GameIcons.star : GameIcons.resultCheck,
                  size: dense ? Space.x14 : Space.x16,
                  color: isNew ? GameColors.gold : c.accent,
                ),
              ),
              Expanded(
                child: Text(perk, style: style.copyWith(color: c.ink)),
              ),
            ],
          ),
      ],
    );
  }
}

/// `.mtart`: one large emoji as a card's picture.
class BigEmoji extends StatelessWidget {
  const BigEmoji(this.emoji, {super.key});

  final String emoji;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.x8),
    child: Text(
      emoji,
      textAlign: TextAlign.center,
      style: GameType.body(54, height: 1),
    ),
  );
}
