import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/game_art.dart';
import 'package:gn_design_system/src/history/history_parts.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.gitem.mh`: a finished game in a list, with its result as a coloured end.
class GameRow extends StatelessWidget {
  const GameRow({
    required this.mark,
    required this.result,
    required this.art,
    required this.game,
    required this.opponents,
    required this.score,
    required this.unit,
    required this.spokenLabel,
    required this.onPressed,
    this.place,
    this.tag,
    this.avatars = const [],
    this.otherScore,
    super.key,
  });

  final GameMark mark;

  /// Such as "Win".
  final String result;

  /// Such as "2nd of 4", when there were more than two.
  final String? place;
  final GameLook art;

  /// Its name and when it was.
  final String game;

  /// A [GameTag], such as "Friendly".
  final Widget? tag;

  /// Of [opponents], three at most.
  final List<Widget> avatars;
  final String opponents;
  final String score;
  final String? otherScore;

  /// What the score counts.
  final String unit;
  final String spokenLabel;
  final VoidCallback onPressed;

  static const double _end = 62;
  static const double _height = 74;
  static const _winLight = Color(0xFF157A3C);
  static const _winDark = Color(0xFF5AD68C);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLarge = isLargeText(context);
    final number = GameType.display(21).copyWith(height: 1);
    final scores = Column(
      crossAxisAlignment: isLarge
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: score,
                style: TextStyle(
                  color: mark == GameMark.win
                      ? (isDark ? _winDark : _winLight)
                      : c.ink,
                ),
              ),
              if (otherScore case final other?) TextSpan(text: ' – $other'),
            ],
          ),
          textDirection: TextDirection.ltr,
          style: number.copyWith(color: c.muted),
        ),
        Text(
          unit,
          style: GameType.body(
            FontSizes.small,
            weight: GameFonts.extraBold,
          ).copyWith(color: c.muted),
        ),
      ],
    );
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: Space.x4,
      children: [
        Row(
          spacing: Space.x6,
          children: [
            GameArt(art, width: 26),
            Expanded(
              child: Text(
                game,
                maxLines: isLarge ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: GameType.body(
                  FontSizes.label,
                  weight: GameFonts.extraBold,
                ).copyWith(color: c.muted),
              ),
            ),
          ],
        ),
        Row(
          spacing: Space.x8,
          children: [
            if (avatars.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (at, avatar) in avatars.indexed)
                    at == 0 ? avatar : Align(widthFactor: .72, child: avatar),
                ],
              ),
            Expanded(
              child: Text(
                opponents,
                maxLines: isLarge ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.black,
                ).copyWith(color: c.ink),
              ),
            ),
          ],
        ),
        ?tag,
        if (isLarge) scores,
      ],
    );
    return Pressable(
      label: spokenLabel,
      onTap: onPressed,
      builder: (context, {required pressed}) => ClipRRect(
        borderRadius: BorderRadius.circular(Radii.button),
        child: ColoredBox(
          color: pressed ? c.line : c.soft,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Result(this),
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: _height),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.x10,
                        vertical: Space.x8,
                      ),
                      child: Row(
                        spacing: Space.x10,
                        children: [
                          Expanded(child: about),
                          if (!isLarge) scores,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The coloured end, with the result and the place.
class _Result extends StatelessWidget {
  const _Result(this.row);

  final GameRow row;

  @override
  Widget build(BuildContext context) {
    final ink = row.mark.ink;
    return Container(
      width: GameRow._end,
      padding: const EdgeInsets.all(Space.x4),
      color: row.mark.fill,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Space.x2,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              row.result,
              style: GameType.display(19).copyWith(color: ink, height: 1.1),
            ),
          ),
          if (row.place case final place?)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                place,
                style: GameType.body(
                  FontSizes.small,
                  weight: GameFonts.black,
                ).copyWith(color: ink),
              ),
            ),
        ],
      ),
    );
  }
}

/// What a [GameTag] says.
enum GameTagTone { coins, friendly, ranked, tournament }

/// `.pltag`: how a game was set up.
class GameTag extends StatelessWidget {
  const GameTag({
    required this.label,
    required this.tone,
    this.icon,
    super.key,
  });

  final String label;
  final GameTagTone tone;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (fill, ink) = switch (tone) {
      GameTagTone.coins ||
      GameTagTone.tournament => (GameColors.gold, GameColors.goldInk),
      GameTagTone.ranked => (c.accent, c.accentInk),
      GameTagTone.friendly => (c.line, c.ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x8,
        vertical: Space.x2,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x4,
        children: [
          ?icon,
          Flexible(
            child: Text(
              label,
              style: GameType.body(
                FontSizes.small,
                weight: GameFonts.black,
              ).copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
