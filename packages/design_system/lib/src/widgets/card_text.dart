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

/// `.gperks`: what something brings, a tick in front of each line.
class PerkList extends StatelessWidget {
  const PerkList(this.perks, {super.key});

  final List<String> perks;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final style = GameType.body(FontSizes.base, weight: GameFonts.bold);
    return Column(
      spacing: Space.x6,
      children: [
        for (final perk in perks)
          Row(
            spacing: Space.x8,
            children: [
              ExcludeSemantics(
                child: GameIcon(
                  GameIcons.resultCheck,
                  size: Space.x16,
                  color: c.accent,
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
