import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// A stage of the training: what it teaches, how far the player is, and its
/// [tiles].
class StageCard extends StatelessWidget {
  const StageCard({
    required this.title,
    required this.about,
    this.figure,
    this.figureLabel,
    this.progress,
    this.prize,
    this.tiles = const [],
    this.isLocked = false,
    super.key,
  });

  final String title;

  /// What it teaches.
  final String about;

  /// Stars so far, such as "12/30", and the same read out.
  final String? figure;
  final String? figureLabel;

  /// From 0 to 1.
  final double? progress;

  /// What finishing it gives, or that it was given.
  final Widget? prize;
  final List<Widget> tiles;

  /// It can't be played yet.
  final bool isLocked;

  static const _columns = 5;
  static const double _titleSize = 21;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final heading = Text(
      title,
      style: GameType.display(
        _titleSize,
        letterSpacing: 0,
      ).copyWith(color: isLocked ? c.muted : c.ink, height: 1.2),
    );
    return GameCard(
      padding: const EdgeInsets.all(Space.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Row(
            spacing: Space.x10,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: TallScript.gap(context, Space.x2),
                  children: [
                    Semantics(header: true, child: heading),
                    Text(
                      about,
                      style: GameType.body(
                        FontSizes.label,
                        weight: GameFonts.bold,
                        height: 1.3,
                      ).copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              if (isLocked)
                GameIcon(GameIcons.lock, size: 26, color: c.muted)
              else if (figure case final figure?)
                Semantics(
                  label: figureLabel,
                  excludeSemantics: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Space.x4,
                    children: [
                      Text(
                        figure,
                        style: GameType.display(
                          FontSizes.h3,
                          letterSpacing: 0,
                        ).copyWith(color: c.ink),
                      ),
                      const GameIcon(
                        GameIcons.star,
                        size: 22,
                        color: GameColors.gold,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (progress case final progress?)
            XpBar.onCard(progress: progress, gold: true),
          for (var from = 0; from < tiles.length; from += _columns)
            Row(
              spacing: Space.x8,
              children: [
                for (var at = from; at < from + _columns; at++)
                  Expanded(
                    child: at < tiles.length ? tiles[at] : const SizedBox(),
                  ),
              ],
            ),
          if (prize case final prize?)
            DefaultTextStyle.merge(
              style: GameType.body(
                FontSizes.body,
                weight: GameFonts.extraBold,
                height: 1.3,
              ).copyWith(color: c.ink),
              child: prize,
            ),
        ],
      ),
    );
  }
}
