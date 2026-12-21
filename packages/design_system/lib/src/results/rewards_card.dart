import 'dart:async';
import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// What a game paid (`.rwd`): tiles for coins, gems, level and ranked
/// points, then a line for each of the rest.
class RewardsCard extends StatelessWidget {
  const RewardsCard({
    required this.title,
    required this.tiles,
    this.lines = const [],
    super.key,
  });

  /// Placeholder tiles while the server works the rewards out.
  const RewardsCard.loading({required this.title, super.key})
    : tiles = const [_Skeleton(), _Skeleton(), _Skeleton()],
      lines = const [];

  final String title;
  final List<Widget> tiles;
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: GameType.display(18).copyWith(color: c.ink),
            ),
          ),
          const SizedBox(height: 10),
          _TileGrid(tiles),
          if (lines.isNotEmpty) const SizedBox(height: 4),
          for (final line in lines)
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: c.soft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DefaultTextStyle.merge(
                style: GameType.body(
                  15,
                  weight: GameFonts.extraBold,
                ).copyWith(color: c.ink),
                child: line,
              ),
            ),
        ],
      ),
    );
  }
}

/// `repeat(auto-fit, minmax(96px, 1fr))`, 8 px apart.
class _TileGrid extends StatelessWidget {
  const _TileGrid(this.tiles);

  final List<Widget> tiles;

  static const double _min = 96;
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final fit = ((box.maxWidth + _gap) / (_min + _gap)).floor();
        final columns = math.max(1, math.min(fit, tiles.length));
        return Column(
          spacing: _gap,
          children: [
            for (var i = 0; i < tiles.length; i += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _gap,
                  children: [
                    for (var k = i; k < i + columns; k++)
                      Expanded(
                        child: k < tiles.length ? tiles[k] : const SizedBox(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// What a [RewardTile] is for, which sets its colours.
enum RewardKind { coins, gems, ranked, rankedLoss }

/// One reward (`.rw`): an icon, the amount and what it is.
class RewardTile extends StatelessWidget {
  const RewardTile({
    required this.kind,
    required this.value,
    required this.label,
    this.icon,
    super.key,
  });

  final RewardKind kind;
  final String value;
  final String label;

  /// 26 px; it takes the tile's ink.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (fill, ink) = switch (kind) {
      RewardKind.coins => (c.soft, mixSrgb(GameColors.goldEdge, c.ink, .8)),
      RewardKind.gems => (c.soft, c.ink),
      RewardKind.ranked => (c.accentSoft, c.accentText),
      RewardKind.rankedLoss => (c.accentSoft, c.bad),
    };
    return _Tile(
      fill: fill,
      label: label,
      labelColor: c.muted,
      children: [
        if (icon != null)
          IconTheme.merge(
            data: IconThemeData(color: c.ink, size: 26),
            child: icon!,
          ),
        Text(
          value,
          style: GameType.display(
            24,
            letterSpacing: 0,
          ).copyWith(height: 1, color: ink),
        ),
      ],
    );
  }
}

/// The level tile (`.rw.lv`): the level and how far to the next, filling
/// up from where it was. Gold all over on a level up.
class LevelTile extends StatelessWidget {
  const LevelTile({
    required this.level,
    required this.label,
    required this.to,
    this.from = 0,
    this.levelUp = false,
    super.key,
  });

  /// Such as "Lv 7".
  final String level;
  final String label;

  /// Progress to the next level before and after the game, 0 to 1.
  final double from;
  final double to;
  final bool levelUp;

  static const _upTrack = Color(0x26000000);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final ink = levelUp ? GameColors.goldInk : c.ink;
    final motion = Motion.of(context);
    final radius = BorderRadius.circular(Radii.pill);
    return _Tile(
      fill: levelUp ? GameColors.gold : c.soft,
      label: label,
      labelColor: levelUp ? ink : c.muted,
      children: [
        Text(
          level,
          style: GameType.display(
            22,
            letterSpacing: 0,
          ).copyWith(height: 1, color: ink),
        ),
        Container(
          height: 8,
          margin: const EdgeInsets.only(top: 5, bottom: 3),
          constraints: const BoxConstraints(maxWidth: 120),
          decoration: BoxDecoration(
            color: levelUp ? _upTrack : c.ink.withValues(alpha: .14),
            borderRadius: radius,
          ),
          alignment: AlignmentDirectional.centerStart,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: motion.isReduced ? to : from, end: to),
            duration: motion.levelFill,
            // `xpgrow 1s .3s ease-out`
            curve: const Interval(.3 / 1.3, 1, curve: Curves.easeOut),
            builder: (context, share, _) => FractionallySizedBox(
              widthFactor: share.clamp(0, 1),
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: levelUp ? GameColors.goldInk : GameColors.gold,
                  borderRadius: radius,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.fill,
    required this.label,
    required this.labelColor,
    required this.children,
  });

  final Color fill;
  final String label;
  final Color labelColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      constraints: const BoxConstraints(minHeight: 84),
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 2,
        children: [
          ...children,
          Text(
            label,
            textAlign: TextAlign.center,
            style: GameType.body(
              12,
              weight: GameFonts.extraBold,
              height: 1.2,
            ).copyWith(color: labelColor),
          ),
        ],
      ),
    ),
  );
}

/// `.sk`: a soft block that fades to 45% and back.
class _Skeleton extends StatefulWidget {
  const _Skeleton();

  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Motion.of(context);
    if (motion.isReduced) {
      _pulse
        ..stop()
        ..value = 0;
    } else {
      _pulse.duration = motion.skeleton;
      if (!_pulse.isAnimating) unawaited(_pulse.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _pulse
        .drive(CurveTween(curve: Curves.easeInOut))
        .drive(Tween(begin: 1, end: .45)),
    child: Container(
      height: 84,
      decoration: BoxDecoration(
        color: GameColors.of(context).soft,
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}
