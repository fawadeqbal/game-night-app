import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/picked_row.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/rank/rank_cards.dart';
import 'package:gn_design_system/src/rank/standings.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.cem` and `.cembig`: the picture of a club. Only for the eye.
class ClubArt extends StatelessWidget {
  const ClubArt(this.emblem, {this.size = 26, super.key});

  static const double big = 52;

  /// An emoji.
  final String emblem;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      emblem,
      textScaler: TextScaler.noScaling,
      style: GameType.body(size, height: 1.15),
    ),
  );
}

/// `.ctag`: the few letters next to a club's name.
class ClubTag extends StatelessWidget {
  const ClubTag(this.tag, {super.key});

  final String tag;

  static const double _radius = 6;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.x6, vertical: 1),
      decoration: BoxDecoration(
        color: mixOklab(c.accent, c.soft, .22),
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: Text(
        tag,
        style: GameType.body(
          FontSizes.small,
          weight: GameFonts.black,
        ).copyWith(color: c.ink, letterSpacing: .4),
      ),
    );
  }
}

/// `.clubhero`: a club at the top of its page.
class ClubHero extends StatelessWidget {
  const ClubHero({
    required this.emblem,
    required this.name,
    required this.tag,
    required this.note,
    super.key,
  });

  final String emblem;
  final String name;
  final String tag;

  /// How many are in it, and how it does this month.
  final String note;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return GameCard(
      child: Row(
        spacing: Space.x14,
        children: [
          ClubArt(emblem, size: ClubArt.big),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: TallScript.gap(context, Space.x4),
              children: [
                Wrap(
                  spacing: Space.x8,
                  runSpacing: Space.x4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        name,
                        style: GameType.display(FontSizes.h1)
                            .copyWith(color: c.ink),
                      ),
                    ),
                    ClubTag(tag),
                  ],
                ),
                Text(
                  note,
                  style: GameType.body(
                    FontSizes.base,
                    weight: GameFonts.bold,
                  ).copyWith(color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `.clr`: a club in a list, or with its [place] in the month's table.
class ClubRow extends StatelessWidget {
  const ClubRow({
    required this.emblem,
    required this.name,
    required this.tag,
    required this.note,
    required this.onPressed,
    this.place,
    this.points,
    this.isMine = false,
    super.key,
  });

  final String emblem;
  final String name;
  final String tag;
  final String note;
  final VoidCallback onPressed;
  final int? place;
  final String? points;
  final bool isMine;

  static const double _placeWidth = 26;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final number = GameType.display(FontSizes.h3).copyWith(color: c.ink);
    return Pressable(
      label: [?place, name, tag, note, ?points].join(', '),
      onTap: onPressed,
      builder: (context, {required pressed}) => Opacity(
        opacity: pressed ? .8 : 1,
        child: PickedBox(
          isPicked: isMine,
          color: c.soft,
          child: Row(
            spacing: Space.x10,
            children: [
              if (place case final place?)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: _placeWidth),
                  child: Text(
                    medalOf(place) ?? '$place',
                    textAlign: TextAlign.center,
                    style: number,
                  ),
                ),
              ClubArt(emblem),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: TallScript.gap(context),
                  children: [
                    Row(
                      spacing: Space.x6,
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GameType.body(
                              FontSizes.base,
                              weight: GameFonts.extraBold,
                            ).copyWith(color: c.ink),
                          ),
                        ),
                        ClubTag(tag),
                      ],
                    ),
                    Text(
                      note,
                      style: GameType.body(
                        FontSizes.small,
                        weight: GameFonts.extraBold,
                      ).copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              if (points case final points?)
                Text(points, style: number)
              else
                GameIcon(PickedRow.chevron, color: c.muted, flips: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.embs`: the pictures a club can have. Each option is one and its name.
class EmblemChoice<T> extends StatelessWidget {
  const EmblemChoice({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Map<T, (String, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.x8,
    runSpacing: Space.x8,
    children: [
      for (final MapEntry(:key, value: (art, name)) in options.entries)
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: key == value,
          child: Pressable(
            label: name,
            onTap: () => onChanged(key),
            builder: (context, {required pressed}) => PickedBox(
              isPicked: key == value,
              color: GameColors.of(context).soft,
              child: SizedBox.square(
                dimension: 34,
                child: Center(child: ClubArt(art, size: 28)),
              ),
            ),
          ),
        ),
    ],
  );
}
