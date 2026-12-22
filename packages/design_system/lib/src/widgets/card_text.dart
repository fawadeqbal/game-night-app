import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// `.kick`: a few small capitals over a title.
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.x2),
    child: Text(
      text.toUpperCase(),
      semanticsLabel: text,
      style: GameType.body(FontSizes.label, weight: GameFonts.black).copyWith(
        color: GameColors.of(context).muted,
        letterSpacing: FontSizes.label * .08,
      ),
    ),
  );
}

/// `.card h2`: what a card is about.
class CardTitle extends StatelessWidget {
  const CardTitle(this.text, {this.textAlign, super.key});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.x6 + 1),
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

/// `.card h3`: one part of a page of cards.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {this.count, super.key});

  final String text;

  /// `.cnt`: how many there are, after it.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final title = Padding(
      padding: const EdgeInsets.only(bottom: Space.x10),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: GameType.display(FontSizes.h2).copyWith(color: c.ink),
        ),
      ),
    );
    return switch (count) {
      null => title,
      final count => Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: Space.x6,
        children: [
          title,
          Padding(
            padding: const EdgeInsets.only(bottom: Space.x10),
            child: Text(
              count,
              style: GameType.body(
                FontSizes.base,
                weight: GameFonts.extraBold,
              ).copyWith(color: c.muted),
            ),
          ),
        ],
      ),
    };
  }
}

/// `.lead`: the sentence under a title.
class Lead extends StatelessWidget {
  const Lead(this.text, {this.textAlign, super.key}) : strong = null;

  /// With one part of [text] in bold, such as an address.
  const Lead.strong(this.text, {required this.strong, super.key})
    : textAlign = null;

  final String text;
  final String? strong;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final style = GameType.body(FontSizes.base)
        .copyWith(color: GameColors.of(context).muted);
    final at = strong == null ? -1 : text.indexOf(strong!);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.x16),
      child: Text.rich(
        TextSpan(
          children: at < 0
              ? [TextSpan(text: text)]
              : [
                  TextSpan(text: text.substring(0, at)),
                  TextSpan(
                    text: strong,
                    style: const TextStyle(fontWeight: GameFonts.bold),
                  ),
                  TextSpan(text: text.substring(at + strong!.length)),
                ],
        ),
        textAlign: textAlign,
        style: style,
      ),
    );
  }
}

/// `.rshg`: what a sheet is about, under its title.
class SheetSubject extends StatelessWidget {
  const SheetSubject(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GameType.body(
      FontSizes.base,
      weight: GameFonts.black,
    ).copyWith(color: GameColors.of(context).muted),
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

/// `.fver`: one line that sums something up, on a soft strip.
class NoteStrip extends StatelessWidget {
  const NoteStrip({required this.icon, required this.text, super.key});

  final GameIconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x12,
        vertical: Space.x10,
      ),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(Radii.button),
      ),
      child: Row(
        spacing: Space.x10,
        children: [
          GameIcon(icon, size: 26, color: c.accentText),
          Expanded(
            child: Text(
              text,
              style: GameType.body(
                FontSizes.base,
                weight: GameFonts.bold,
                height: 1.4,
              ).copyWith(color: c.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// `.exists`: something to decide inside a form, on a soft panel.
class NotePanel extends StatelessWidget {
  const NotePanel({
    required this.title,
    required this.body,
    required this.children,
    super.key,
  });

  final String title;
  final String body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: Space.x10),
        padding: const EdgeInsets.all(Space.x12),
        decoration: BoxDecoration(
          color: c.soft,
          borderRadius: BorderRadius.circular(Radii.button),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x8,
          children: [
            Text(
              title,
              style: GameType.body(
                FontSizes.base,
                weight: GameFonts.extraBold,
              ).copyWith(color: c.ink),
            ),
            Text(
              body,
              style: GameType.body(
                FontSizes.base,
                weight: GameFonts.bold,
              ).copyWith(color: c.muted),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}
