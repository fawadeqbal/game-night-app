import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/results/celebration_art.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:gn_design_system/src/widgets/swipe_actions.dart';
import 'package:material_ui/material_ui.dart';

/// How far a tournament is, by its colour.
enum CupMood { signUp, live, finished, won }

/// What a [CupTag] says.
enum CupTagLook { signUp, live, plain, organiser, public, coins }

/// `.tcst`, `.tcrole` and `.tcpot`: a word or two in small capitals.
class CupTag extends StatelessWidget {
  const CupTag(this.text, {this.look = CupTagLook.plain, super.key})
    : child = null;

  /// Something with coins in it, not in capitals.
  const CupTag.coins(this.child, {super.key})
    : text = '',
      look = CupTagLook.coins;

  final String text;
  final Widget? child;
  final CupTagLook look;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (fill, ink) = switch (look) {
      CupTagLook.signUp || CupTagLook.public => (c.accentSoft, c.accentText),
      CupTagLook.live => (
        c.bad,
        // Light red in the dark, where white would not stand out.
        c.bad.computeLuminance() > .3 ? GameColors.goldInk : GameColors.onFelt,
      ),
      CupTagLook.plain => (c.soft, c.ink),
      CupTagLook.organiser => (GameColors.gold, GameColors.goldInk),
      CupTagLook.coins => (mixOklab(GameColors.gold, c.card, .22), c.ink),
    };
    final style = GameType.body(
      FontSizes.caption,
      weight: GameFonts.black,
      height: 1.4,
    ).copyWith(color: ink, letterSpacing: .33);
    return Container(
      constraints: const BoxConstraints(minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: Space.x8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x4,
        children: [
          if (look == CupTagLook.live)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
            ),
          Flexible(
            child: child == null
                ? Text(text.toUpperCase(), semanticsLabel: text, style: style)
                : DefaultTextStyle.merge(style: style, child: child!),
          ),
        ],
      ),
    );
  }
}

/// `.tcbar`: how full it is. Only for the eye.
class FillBar extends StatelessWidget {
  const FillBar(this.share, {this.height = 6, super.key});

  /// From 0 to 1.
  final double share;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.pill),
        child: ColoredBox(
          color: c.soft,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: share.clamp(0, 1),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: BorderRadius.circular(Radii.pill),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.tcard`: a tournament in a list.
class TournamentCard extends StatelessWidget {
  const TournamentCard({
    required this.picture,
    required this.mood,
    required this.tags,
    required this.name,
    required this.facts,
    required this.note,
    required this.onPressed,
    this.full,
    this.action,
    super.key,
  });

  /// The game.
  final Widget picture;
  final CupMood mood;
  final List<Widget> tags;
  final String name;

  /// What it is about, each with its icon.
  final List<(GameIconData?, String)> facts;

  /// Who is in it, how far it is, or who won.
  final String note;

  /// How full it is, from 0 to 1, while players can still sign up.
  final double? full;

  /// A `RowButton`.
  final Widget? action;
  final VoidCallback onPressed;

  static const double _radius = 20;

  bool get _isOver => mood == CupMood.finished || mood == CupMood.won;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isLarge = isLargeText(context);
    final radius = SwipeActions.radiusOf(context, _radius);
    final edge = switch (mood) {
      CupMood.signUp => c.accent,
      CupMood.live => c.bad,
      CupMood.finished => c.muted.withValues(alpha: .5),
      CupMood.won => GameColors.gold,
    };
    return Pressable(
      label: '$name. $note',
      onTap: onPressed,
      builder: (context, {required pressed}) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          // It would fall on the buttons behind a swiped card.
          boxShadow: radius == 0 ? null : Shadows.soft,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            foregroundDecoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: edge, width: Space.x4),
              ),
            ),
            color: pressed ? c.soft : c.card,
            padding: EdgeInsets.fromLTRB(
              Space.x12,
              _isOver ? Space.x10 : Space.x12,
              Space.x14,
              _isOver ? Space.x10 : Space.x12,
            ),
            child: Row(
              spacing: Space.x14,
              children: [
                if (!isLarge) _Picture(picture, isSmall: _isOver),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Space.x4,
                    children: [
                      Wrap(
                        spacing: Space.x6,
                        runSpacing: Space.x4,
                        children: tags,
                      ),
                      Text(
                        name,
                        maxLines: isLarge ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: GameType.display(
                          _isOver ? FontSizes.title : FontSizes.h3,
                          letterSpacing: 0,
                        ).copyWith(color: c.ink, height: 1.15),
                      ),
                      Wrap(
                        spacing: Space.x12,
                        runSpacing: Space.x4,
                        children: [
                          for (final (icon, text) in facts) _Fact(icon, text),
                        ],
                      ),
                      if (full case final full?) FillBar(full),
                      Row(
                        spacing: Space.x6,
                        children: [
                          if (_isOver)
                            const GameIcon(
                              GameIcons.cupCrown,
                              size: 15,
                              color: GameColors.gold,
                            ),
                          Flexible(
                            child: Text(
                              note,
                              style:
                                  GameType.body(
                                    FontSizes.label,
                                    weight: GameFonts.extraBold,
                                  ).copyWith(
                                    color: switch (mood) {
                                      CupMood.won => c.accentText,
                                      CupMood.finished => c.ink,
                                      _ => c.muted,
                                    },
                                  ),
                            ),
                          ),
                        ],
                      ),
                      if (isLarge) ?action,
                    ],
                  ),
                ),
                if (!isLarge) ?action,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text);

  final GameIconData? icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x4,
      children: [
        if (icon case final icon?) GameIcon(icon, size: 14, color: c.muted),
        Flexible(
          child: Text(
            text,
            style: GameType.body(
              FontSizes.dock,
              weight: GameFonts.extraBold,
            ).copyWith(color: c.muted),
          ),
        ),
      ],
    );
  }
}

/// `.tcart`: the game, with a cup in the corner.
class _Picture extends StatelessWidget {
  const _Picture(this.picture, {required this.isSmall});

  final Widget picture;
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final size = isSmall ? 56.0 : 76.0;
    final corner = isSmall ? 22.0 : 28.0;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(isSmall ? 14 : 18),
      ),
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(Space.x4),
              child: picture,
            ),
          ),
          PositionedDirectional(
            end: 3,
            bottom: 3,
            child: Container(
              width: corner,
              height: corner,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.trophyHi, c.trophy],
                ),
                borderRadius: BorderRadius.circular(isSmall ? 7 : 9),
                border: Border.all(color: GameColors.goldEdge, width: 1.5),
              ),
              child: CupArt(isSmall ? 15 : 20),
            ),
          ),
        ],
      ),
    );
  }
}
