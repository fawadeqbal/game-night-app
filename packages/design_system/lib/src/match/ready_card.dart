import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/match/lit_card.dart';
import 'package:gn_design_system/src/match/match_face.dart';
import 'package:gn_design_system/src/match/versus_badge.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.gsready`: the last look before the board: the game, who plays, and who
/// starts. A bar shows how long it stays.
class ReadyCard extends StatelessWidget {
  const ReadyCard({
    required this.colors,
    required this.art,
    required this.game,
    required this.kind,
    required this.players,
    required this.headline,
    required this.starts,
    required this.progress,
    this.isGrand = false,
    super.key,
  });

  final StepColors colors;

  /// A `GameArt`.
  final Widget art;
  final String game;

  /// What is played for.
  final Widget kind;

  /// `MatchFace`s, in the order they play.
  final List<Widget> players;

  /// "Get ready!"
  final String headline;

  /// Who has the first move.
  final String starts;

  /// From 0 to 1, when the board comes.
  final Animation<double> progress;
  final bool isGrand;

  static const double _artSize = 86;
  static const _artFill = Color(0x38000000);

  @override
  Widget build(BuildContext context) => LitCard(
    colors: colors,
    isGrand: isGrand,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x10,
      children: [
        ExcludeSemantics(
          child: Container(
            width: _artSize,
            height: _artSize,
            padding: const EdgeInsets.all(Space.x10),
            decoration: BoxDecoration(
              color: _artFill,
              borderRadius: BorderRadius.circular(22),
            ),
            child: art,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [LitTitle(game), kind],
        ),
        MatchFaces(players),
        StepIn(scale: 1.8, child: LitTitle(headline, isGold: true)),
        Text(
          starts,
          style: GameType.body(FontSizes.title, weight: GameFonts.black),
        ),
        ExcludeSemantics(child: _Bar(progress)),
      ],
    ),
  );
}

/// `.gsbar`.
class _Bar extends StatelessWidget {
  const _Bar(this.progress);

  final Animation<double> progress;

  static const double _height = 8;
  static const double _width = 260;
  static const _track = Color(0x2EFFFFFF);
  static const _from = Color(0xFFFFE08A);

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(Radii.pill),
    child: Container(
      width: _width,
      height: _height,
      color: _track,
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, bar) =>
            FractionallySizedBox(widthFactor: progress.value, child: bar),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [_from, GameColors.gold]),
          ),
          child: SizedBox.expand(),
        ),
      ),
    ),
  );
}
