import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/profile/profile_tiles.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// What a [TrophyTile] is made of.
enum TrophyMetal {
  gold(
    [Color(0xFFFFF0B8), Color(0xFFFFD25E), Color(0xFFE0A52A)],
    Color(0xFF9C6E12),
    Color(0xFF3A2606),
  ),
  silver(
    [Color(0xFFFFFFFF), Color(0xFFD5DBE3), Color(0xFFA7B0BC)],
    Color(0xFF6C7684),
    Color(0xFF26303A),
  ),
  bronze(
    [Color(0xFFFFD9B5), Color(0xFFE4A06A), Color(0xFFCB834E)],
    Color(0xFF7A4520),
    Color(0xFF3A1D06),
  );

  const TrophyMetal(this.colors, this.edge, this.ink);

  final List<Color> colors;
  final Color edge;
  final Color ink;
}

/// Its colour drained and faded, for what isn't won yet.
class _Faded extends StatelessWidget {
  const _Faded({required this.child, required this.isFaded});

  final Widget child;
  final bool isFaded;

  static const _gray = ColorFilter.matrix([
    .2126, .7152, .0722, 0, 0, //
    .2126, .7152, .0722, 0, 0,
    .2126, .7152, .0722, 0, 0,
    0, 0, 0, .5, 0,
  ]);

  @override
  Widget build(BuildContext context) =>
      isFaded ? ColorFiltered(colorFilter: _gray, child: child) : child;
}

/// `.cb`: how many trophies of one metal there are in the cabinet.
class TrophyTile extends StatelessWidget {
  const TrophyTile({
    required this.metal,
    required this.emoji,
    required this.count,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final TrophyMetal metal;
  final String emoji;
  final int count;
  final String label;
  final VoidCallback onPressed;

  static const double _depth = 5;
  static const double _emoji = 34;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isWon = count > 0;
    final ink = isWon ? metal.ink : c.muted;
    return Pressable(
      label: '$label, $count',
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: _depth / 2,
        child: Container(
          margin: const EdgeInsets.only(bottom: _depth),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x6,
            vertical: Space.x12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Space.x16),
            gradient: isWon
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: metal.colors,
                  )
                : null,
            border: isWon ? null : Border.all(color: c.tileEdge),
            boxShadow: isWon
                ? [
                    BoxShadow(
                      color: metal.edge,
                      offset: const Offset(0, _depth),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              _Faded(
                isFaded: !isWon,
                child: Text(
                  emoji,
                  textScaler: TextScaler.noScaling,
                  style: GameType.body(_emoji, height: 1.15),
                ),
              ),
              Text(
                '$count',
                style: GameType.display(FontSizes.h1L).copyWith(color: ink),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.label,
                  weight: GameFonts.extraBold,
                  height: 1.2,
                ).copyWith(color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.trl li`: a tournament and how it went.
class TrophyRow extends StatelessWidget {
  const TrophyRow({
    required this.emoji,
    required this.title,
    required this.detail,
    required this.onPressed,
    super.key,
  });

  final String emoji;
  final String title;
  final String detail;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: '$title, $detail',
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: 2,
        child: Container(
          constraints: const BoxConstraints(minHeight: HitTarget.button),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x12,
            vertical: Space.x10,
          ),
          decoration: BoxDecoration(
            color: c.soft,
            borderRadius: BorderRadius.circular(Radii.button),
          ),
          child: Row(
            spacing: Space.x12,
            children: [
              Text(emoji, style: GameType.body(FontSizes.h1, height: 1.2)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GameType.body(
                        FontSizes.base,
                        weight: GameFonts.black,
                      ).copyWith(color: c.ink),
                    ),
                    Text(
                      detail,
                      style: GameType.body(
                        FontSizes.label,
                        weight: GameFonts.bold,
                      ).copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              GameIcon(
                GameIcons.chev,
                size: FontSizes.h2,
                color: c.muted,
                flips: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.bi`: the round picture of a badge, gold once it is won.
class BadgeMedal extends StatelessWidget {
  const BadgeMedal(
    this.emoji, {
    required this.isWon,
    this.size = 54,
    super.key,
  });

  final String emoji;
  final bool isWon;
  final double size;

  static const _shine = Color(0xFFFFF3C4);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isWon ? null : GameColors.of(context).line,
        gradient: isWon
            ? const RadialGradient(
                center: Alignment(-.3, -.4),
                colors: [_shine, GameColors.gold],
              )
            : null,
      ),
      child: _Faded(
        isFaded: !isWon,
        child: Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: GameType.body(size / 2, height: 1.2),
        ),
      ),
    ),
  );
}

/// `.bd`: a badge, and how far away it is.
class BadgeTile extends StatelessWidget {
  const BadgeTile({
    required this.emoji,
    required this.name,
    required this.description,
    required this.isWon,
    required this.progress,
    required this.progressLabel,
    required this.spokenLabel,
    required this.onPressed,
    super.key,
  });

  final String emoji;
  final String name;
  final String description;
  final bool isWon;

  /// 0 to 1.
  final double progress;

  /// "3 of 10".
  final String progressLabel;
  final String spokenLabel;
  final VoidCallback onPressed;

  static const double _bar = 6;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    TextStyle small(FontWeight weight) => GameType.body(
      FontSizes.small,
      weight: weight,
      height: 1.3,
    ).copyWith(color: c.muted);
    return Pressable(
      label: spokenLabel,
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: 2,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x10,
            vertical: Space.x14,
          ),
          decoration: BoxDecoration(
            color: isWon ? mixOklab(GameColors.gold, c.card, .22) : c.soft,
            borderRadius: BorderRadius.circular(Space.x18),
            border: Border.all(
              color: isWon ? mixOklab(GameColors.gold, c.card, .7) : c.soft,
              width: 2,
            ),
          ),
          child: Column(
            spacing: Space.x3,
            children: [
              BadgeMedal(emoji, isWon: isWon),
              Padding(
                padding: const EdgeInsets.only(top: Space.x4),
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: GameType.body(
                    FontSizes.bodyL,
                    weight: GameFonts.black,
                    height: 1.2,
                  ).copyWith(color: c.ink),
                ),
              ),
              Text(
                description,
                textAlign: TextAlign.center,
                style: small(GameFonts.bold),
              ),
              if (!isWon) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.x14,
                    vertical: Space.x3,
                  ),
                  child: SizedBox(
                    height: _bar,
                    child: XpBar.onCard(progress: progress),
                  ),
                ),
                Text(progressLabel, style: small(GameFonts.black)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
