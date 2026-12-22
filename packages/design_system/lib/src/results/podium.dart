import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/results/crown.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:material_ui/material_ui.dart';

/// A player as one of a side, such as the second of a team on the [Podium].
@immutable
final class PlayerFace {
  const PlayerFace({required this.name, required this.color, this.image});

  final String name;
  final Color color;
  final ImageProvider? image;
}

/// A player on the [Podium], in finishing order. A team of two shares one
/// block: it is one [PodiumPlayer] with a [partner].
@immutable
final class PodiumPlayer {
  const PodiumPlayer({
    required this.name,
    required this.color,
    required this.place,
    required this.placeLabel,
    required this.score,
    required this.unit,
    this.image,
    this.partner,
    this.teamName,
    this.me = false,
    this.left = false,
    this.forfeit = false,
  });

  final String name;
  final Color color;
  final ImageProvider? image;
  final PlayerFace? partner;

  /// Both names, such as "Fawad & Sara". Set with [partner].
  final String? teamName;

  /// What stands on the block.
  String get title => teamName ?? name;

  /// 1 for the winner; equal scores share a place.
  final int place;

  /// The place in words on the block ("1st"), or a dash.
  final String placeLabel;
  final String score;

  /// The small word under the score ("points", or "left").
  final String unit;
  final bool me;

  /// No longer in the room: dimmed.
  final bool left;

  /// Left during the game: dimmed, no crown, score struck through.
  final bool forfeit;
}

/// The top three on blocks (second, first, third) and a short list for
/// everyone else (`.scpod`, `.screst`).
class Podium extends StatelessWidget {
  const Podium({
    required this.players,
    this.entrance = kAlwaysCompleteAnimation,
    super.key,
  });

  /// In finishing order.
  final List<PodiumPlayer> players;

  /// Runs 0 to 1 as the banner comes in: blocks rise, avatars drop.
  final Animation<double> entrance;

  static const _maxWidths = [0.0, 160.0, 300.0, 420.0];

  @override
  Widget build(BuildContext context) {
    final top = players.take(3).toList();
    final order = switch (top) {
      [final a, final b, final c] => [b, a, c],
      [final a, final b] => [b, a],
      _ => top,
    };
    final rest = players.skip(3).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _maxWidths[top.length]),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 10,
            children: [
              for (final p in order)
                Expanded(
                  child: _Stand(player: p, entrance: entrance),
                ),
            ],
          ),
        ),
        if (rest.isNotEmpty) _Rest(rest),
      ],
    );
  }
}

String _spoken(PodiumPlayer p) =>
    '${p.placeLabel}, ${p.title}, ${p.score} ${p.unit}';

/// One player on a block (`.pd`).
class _Stand extends StatelessWidget {
  const _Stand({required this.player, required this.entrance});

  final PodiumPlayer player;
  final Animation<double> entrance;

  static const silver = Color(0xFFDFE3EA);
  static const bronze = Color(0xFFE9A86C);
  static const ring = Color(0x40FFFFFF);
  static const blockEdge = Color(0x14000000);
  static const scoreShadow = Shadow(
    offset: Offset(0, 2),
    color: Color(0x40000000),
  );

  /// The part of the .95 s entrance from [start] for [length] seconds.
  Animation<double> _part(double start, double length, Curve curve) =>
      entrance.drive(
        CurveTween(
          curve: Interval(
            start / .95,
            math.min(1, (start + length) / .95),
            curve: curve,
          ),
        ),
      );

  static const _crown = Size(40, 40 * 60 / 84);

  @override
  Widget build(BuildContext context) {
    final p = player;
    final first = p.place == 1;
    final crowned = first && !p.forfeit;
    final (height, fill) = switch (p.place) {
      1 => (78.0, GameColors.gold),
      2 => (56.0, silver),
      _ => (40.0, bronze),
    };
    // Seconds into the .95 s entrance: `rsrise` .55 s, `rsdrop` .45 s, each
    // .15 s later for the winner.
    final late = first ? .15 : 0.0;
    final rise = _part(.1 + late, .55, const Cubic(.2, .9, .3, 1));
    final drop = _part(.35 + late, .45, const Cubic(.2, 1.3, .4, 1));
    final width = MediaQuery.sizeOf(context).width;
    return Semantics(
      label: _spoken(p),
      excludeSemantics: true,
      child: Opacity(
        opacity: p.left || p.forfeit ? .62 : 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: drop,
              builder: (context, child) => Opacity(
                opacity: drop.value.clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(0, -18 * (1 - drop.value)),
                  child: child,
                ),
              ),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    // The crown overlaps the avatar by 6 px, less the 2 px gap.
                    padding: EdgeInsets.only(
                      top: crowned ? _crown.height - 4 : 0,
                    ),
                    child: _Faces(p, isFirst: first),
                  ),
                  if (crowned)
                    const CustomPaint(size: _crown, painter: CrownPainter()),
                ],
              ),
            ),
            // Flutter rounds a line's height up to whole pixels where CSS keeps
            // the fraction, so the gaps give back what the lines above took.
            const SizedBox(height: 6),
            Text(
              p.title,
              maxLines: p.partner == null ? 1 : 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: GameType.body(
                15,
                weight: GameFonts.black,
              ).copyWith(color: p.me ? GameColors.gold : GameColors.onFelt),
            ),
            const SizedBox(height: 1.5),
            Text(
              p.score,
              maxLines: 1,
              style:
                  GameType.display(
                    (width * .08).clamp(26.0, 34.0),
                    letterSpacing: 0,
                  ).copyWith(
                    height: 1,
                    color: GameColors.onFelt,
                    shadows: const [scoreShadow],
                    decoration: p.forfeit ? TextDecoration.lineThrough : null,
                    decorationColor: GameColors.onFelt,
                    decorationThickness: 2,
                  ),
            ),
            const SizedBox(height: 1.2),
            Opacity(
              opacity: GameColors.onFeltSoft,
              child: Text(
                p.unit.toUpperCase(),
                maxLines: 1,
                style: GameType.body(
                  11,
                  weight: GameFonts.extraBold,
                ).copyWith(letterSpacing: .88, color: GameColors.onFelt),
              ),
            ),
            const SizedBox(height: 9.5),
            AnimatedBuilder(
              animation: rise,
              builder: (context, child) => Transform.scale(
                scaleY: rise.value,
                alignment: Alignment.bottomCenter,
                child: child,
              ),
              child: Container(
                width: double.infinity,
                height: height,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // inset 0 -8px 0 rgba(0,0,0,.08)
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 8,
                      child: ColoredBox(color: blockEdge),
                    ),
                    Text(
                      p.placeLabel,
                      style: GameType.display(
                        20,
                        letterSpacing: 0,
                      ).copyWith(height: 1.5, color: GameColors.goldInk),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Who stands on a block: one player, or two partners side by side.
class _Faces extends StatelessWidget {
  const _Faces(this.player, {required this.isFirst});

  final PodiumPlayer player;
  final bool isFirst;

  static const double _overlap = 12;

  @override
  Widget build(BuildContext context) {
    final size = isFirst ? 64.0 : 50.0;
    Widget face(String name, Color color, ImageProvider? image) => GameAvatar(
      name: name,
      color: color,
      image: image,
      size: size,
      fontSize: isFirst ? 28 : 22,
      ring: isFirst ? AvatarRing.gold : const AvatarRing(_Stand.ring, 4),
    );
    final first = face(player.name, player.color, player.image);
    final partner = player.partner;
    if (partner == null) return first;
    return SizedBox(
      width: size * 2 - _overlap,
      height: size,
      child: Stack(
        children: [
          PositionedDirectional(start: 0, child: first),
          PositionedDirectional(
            end: 0,
            child: face(partner.name, partner.color, partner.image),
          ),
        ],
      ),
    );
  }
}

/// Fourth place and below, in a panel under the blocks.
class _Rest extends StatelessWidget {
  const _Rest(this.players);

  final List<PodiumPlayer> players;

  static const mine = Color(0x1FFFFFFF);

  @override
  Widget build(BuildContext context) {
    final style = GameType.body(
      16,
      weight: GameFonts.black,
    ).copyWith(color: GameColors.onFelt);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: GameColors.of(context).shade.withValues(alpha: .4),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        spacing: 6,
        children: [
          for (final p in players)
            Semantics(
              label: _spoken(p),
              excludeSemantics: true,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: p.me ? mine : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  spacing: 8,
                  children: [
                    SizedBox(
                      width: 24,
                      child: Opacity(
                        opacity: GameColors.onFeltSoft,
                        child: Text(
                          p.forfeit ? '–' : '${p.place}',
                          style: style,
                        ),
                      ),
                    ),
                    GameAvatar(
                      name: p.name,
                      color: p.color,
                      image: p.image,
                      size: 32,
                      fontSize: 15,
                    ),
                    Expanded(
                      child: Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                    ),
                    Text(
                      p.score,
                      style: GameType.display(
                        20,
                        letterSpacing: 0,
                      ).copyWith(height: 1.5, color: GameColors.onFelt),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
