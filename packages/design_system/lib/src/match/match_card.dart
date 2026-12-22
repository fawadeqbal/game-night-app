import 'package:gn_design_system/src/match/lit_card.dart';
import 'package:gn_design_system/src/match/match_face.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.mm`: a player looking for another at a table, and the moment they meet.
/// The card stays the same, only the other side fills in.
class MatchCard extends StatelessWidget {
  const MatchCard({
    required this.colors,
    required this.emblem,
    required this.title,
    required this.tagline,
    required this.mine,
    required this.theirs,
    required this.prize,
    required this.status,
    required this.place,
    this.isFound = false,
    this.isGrand = false,
    super.key,
  });

  final StepColors colors;

  /// The table's own small picture, name and line.
  final Widget emblem;
  final String title;
  final String tagline;
  final Widget mine;
  final Widget theirs;

  /// A [MatchPrize].
  final Widget prize;

  /// What goes on, such as how long it takes already.
  final Widget status;

  /// The game, and what it is played for.
  final String place;
  final bool isFound;
  final bool isGrand;

  @override
  Widget build(BuildContext context) => LitCard(
    colors: colors,
    isGrand: isGrand,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x14,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [_Emblem(emblem), LitTitle(title), Text(tagline)],
        ),
        MatchFaces([mine, theirs], beats: !isFound),
        prize,
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.x4,
          children: [
            DefaultTextStyle.merge(
              style: GameType.body(
                isFound ? FontSizes.titleL : FontSizes.bodyL,
                weight: GameFonts.black,
              ).copyWith(color: isFound ? LitTitle.gold : null),
              child: status,
            ),
            Text(place),
          ],
        ),
      ],
    ),
  );
}

class _Emblem extends StatelessWidget {
  const _Emblem(this.child);

  final Widget child;

  static const double _size = 46;
  static const _fill = Color(0x38000000);
  static const _ring = Color(0x40FFFFFF);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: _size,
      height: _size,
      margin: const EdgeInsets.only(bottom: Space.x4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _fill,
        shape: BoxShape.circle,
        border: Border.all(color: _ring, width: 2),
      ),
      child: child,
    ),
  );
}

/// `.mmpz`: what the winner gets.
class MatchPrize extends StatelessWidget {
  const MatchPrize({
    required this.label,
    required this.prize,
    this.art,
    this.note,
    super.key,
  });

  final String label;

  /// The amount, in the style around it.
  final Widget prize;

  /// Over it, such as a `CoinPile`.
  final Widget? art;

  /// Under it, such as the entry.
  final Widget? note;

  @override
  Widget build(BuildContext context) => LitWell(
    isGold: true,
    padding: const EdgeInsets.fromLTRB(26, 10, 26, 12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?art,
        Text(
          label.toUpperCase(),
          style: GameType.body(
            FontSizes.caption,
            weight: GameFonts.black,
          ).copyWith(letterSpacing: 1.2),
        ),
        DefaultTextStyle.merge(
          style: GameType.display(
            36,
            letterSpacing: 0,
          ).copyWith(height: 1.1, color: LitTitle.gold),
          child: prize,
        ),
        if (note case final note?)
          DefaultTextStyle.merge(
            style: GameType.body(FontSizes.small, weight: GameFonts.extraBold),
            child: note,
          ),
      ],
    ),
  );
}
