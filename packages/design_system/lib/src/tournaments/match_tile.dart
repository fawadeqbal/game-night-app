import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// One side of a [MatchTile].
@immutable
class MatchPlayer {
  const MatchPlayer({
    required this.name,
    this.avatar,
    this.score = '',
    this.isWinner = false,
    this.isOut = false,
  });

  final String name;

  /// [MatchTile.avatar] wide. Null while nobody is there: [name] says who may
  /// come.
  final Widget? avatar;
  final String score;
  final bool isWinner;
  final bool isOut;
}

/// How a match stands, by the colour of its word.
enum MatchTone { plain, ready, mine, live }

/// `.bm`: a match of a tournament. A tap tells more.
class MatchTile extends StatelessWidget {
  const MatchTile({
    required this.first,
    required this.second,
    required this.status,
    required this.tone,
    required this.onPressed,
    this.isMine = false,
    super.key,
  });

  final MatchPlayer first;
  final MatchPlayer second;
  final String status;
  final MatchTone tone;

  /// This player is in it.
  final bool isMine;
  final VoidCallback onPressed;

  static const double avatar = 26;
  static const double _radius = 14;

  /// Half of the word over it. All of it with large text, so it covers no
  /// score.
  static const double _word = 9;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isLarge = isLargeText(context);
    final scale = MediaQuery.textScalerOf(context).scale;
    final (fill, ink) = switch (tone) {
      MatchTone.plain => (c.line, c.muted),
      MatchTone.ready => (mixOklab(c.accent, c.card, .3), c.ink),
      MatchTone.mine => (c.accent, c.accentInk),
      MatchTone.live => (GameColors.gold, GameColors.goldInk),
    };
    final edge = tone == MatchTone.live
        ? GameColors.gold
        : isMine
        ? c.accent
        : null;
    String read(MatchPlayer p) =>
        p.score.isEmpty ? p.name : '${p.name} ${p.score}';
    return Pressable(
      label: '${read(first)}, ${read(second)}. $status',
      onTap: onPressed,
      builder: (context, {required pressed}) => Stack(
        children: [
          Container(
            // The word sits on the edge, and is part of the button.
            margin: EdgeInsets.only(top: scale(_word) * (isLarge ? 1.6 : 1)),
            padding: const EdgeInsets.all(Space.x6),
            decoration: BoxDecoration(
              color: pressed ? c.line : c.soft,
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(color: edge ?? c.soft, width: 2),
              boxShadow: isMine && tone != MatchTone.plain
                  ? [
                      BoxShadow(
                        color: c.accent.withValues(alpha: .3),
                        spreadRadius: Space.x4,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              spacing: Space.x3,
              mainAxisSize: MainAxisSize.min,
              children: [_side(c, first), _side(c, second)],
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: Space.x8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Space.x8),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Text(
                status.toUpperCase(),
                style: GameType.body(
                  FontSizes.caption,
                  weight: GameFonts.black,
                ).copyWith(color: ink, letterSpacing: .44),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _side(GameColors c, MatchPlayer player) {
    final isOpen = player.avatar == null;
    final ink = player.isWinner
        ? GameColors.goldInk
        : isOpen || player.isOut
        ? c.muted
        : c.ink;
    return Container(
      constraints: const BoxConstraints(minHeight: 34),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x6,
        vertical: Space.x4,
      ),
      decoration: player.isWinner
          ? BoxDecoration(
              color: GameColors.gold,
              borderRadius: BorderRadius.circular(9),
            )
          : null,
      child: Row(
        spacing: Space.x8,
        children: [
          player.avatar ??
              Container(
                width: avatar,
                height: avatar,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: c.muted, width: 2),
                ),
                child: Text(
                  '?',
                  textScaler: TextScaler.noScaling,
                  style: GameType.display(FontSizes.label)
                      .copyWith(color: c.muted),
                ),
              ),
          Expanded(
            child: Text(
              player.name,
              maxLines: isOpen ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: GameType.body(
                FontSizes.body,
                weight: isOpen ? GameFonts.bold : GameFonts.extraBold,
                height: 1.25,
              ).copyWith(color: ink),
            ),
          ),
          if (player.score.isNotEmpty)
            Text(
              player.score,
              style: GameType.display(
                FontSizes.titleL,
                letterSpacing: 0,
              ).copyWith(color: ink),
            ),
        ],
      ),
    );
  }
}
