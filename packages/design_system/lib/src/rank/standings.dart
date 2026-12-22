import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/rank/rank_cards.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// The medal of the first three places.
String? medalOf(int place) => switch (place) {
  1 => '🥇',
  2 => '🥈',
  3 => '🥉',
  _ => null,
};

/// `.rkb li`: one player in a table: place, avatar, name, a note, something
/// about them and their points.
class StandingRow extends StatelessWidget {
  const StandingRow({
    required this.place,
    required this.avatar,
    required this.name,
    required this.note,
    required this.points,
    this.tag,
    this.isMe = false,
    this.isFinal = false,
    this.onOpen,
    super.key,
  });

  final int place;
  final Widget avatar;
  final String name;
  final String note;
  final String points;

  /// Such as a `TierChip`.
  final Widget? tag;
  final bool isMe;

  /// The table is closed, so the first three get their medals.
  final bool isFinal;

  /// Shows who they are.
  final VoidCallback? onOpen;

  static const double _placeWidth = 34;
  static const double _pointsWidth = 44;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final number = GameType.display(FontSizes.h3).copyWith(color: c.ink);
    final row = MergeSemantics(
      child: PickedBox(
        isPicked: isMe,
        color: c.card,
        child: Row(
          spacing: Space.x10,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: _placeWidth),
              child: Text(
                (isFinal ? medalOf(place) : null) ?? '$place',
                semanticsLabel: '$place',
                textAlign: TextAlign.center,
                style: number,
              ),
            ),
            ExcludeSemantics(child: avatar),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TallScript.gap(context),
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      FontSizes.base,
                      weight: GameFonts.extraBold,
                    ).copyWith(color: c.ink),
                  ),
                  Text(
                    note,
                    maxLines: isLargeText(context) ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      FontSizes.small,
                      weight: GameFonts.extraBold,
                    ).copyWith(color: c.muted),
                  ),
                  if (isLargeText(context)) ?tag,
                ],
              ),
            ),
            if (!isLargeText(context)) ?tag,
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: _pointsWidth),
              child: Text(points, textAlign: TextAlign.end, style: number),
            ),
          ],
        ),
      ),
    );
    return onOpen == null
        ? row
        : Pressable(
            onTap: onOpen,
            label: ['$place', name, note, points].join('. '),
            builder: (context, {required pressed}) => row,
          );
  }
}

/// `.gap`: places that are left out of a table.
class StandingGap extends StatelessWidget {
  const StandingGap({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      '· · ·',
      textAlign: TextAlign.center,
      style: GameType.body(
        FontSizes.base,
        height: 1,
      ).copyWith(color: GameColors.onFelt),
    ),
  );
}

/// `.pastl li`: a table that is closed, with who came first.
class PastCard extends StatelessWidget {
  const PastCard({
    required this.title,
    required this.detail,
    required this.mine,
    required this.podium,
    super.key,
  });

  final String title;
  final String detail;

  /// How the player did.
  final Widget mine;
  final List<PodiumLine> podium;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x6,
        children: [
          Row(
            spacing: Space.x8,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: GameType.display(FontSizes.h3)
                        .copyWith(color: c.ink),
                  ),
                ),
              ),
              Text(
                detail,
                style: GameType.body(
                  FontSizes.label,
                  weight: GameFonts.extraBold,
                ).copyWith(color: c.muted),
              ),
            ],
          ),
          DefaultTextStyle.merge(
            style: GameType.body(
              FontSizes.base,
              weight: GameFonts.bold,
            ).copyWith(color: c.ink),
            child: mine,
          ),
          ...podium,
        ],
      ),
    );
  }
}

/// `.pastt li`: one of the first three.
class PodiumLine extends StatelessWidget {
  const PodiumLine({
    required this.place,
    required this.avatar,
    required this.name,
    required this.points,
    super.key,
  });

  final int place;
  final Widget avatar;
  final String name;
  final String points;

  /// Of [avatar].
  static const double avatarSize = 28;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final style = GameType.body(
      FontSizes.base,
      weight: GameFonts.extraBold,
    ).copyWith(color: c.ink);
    return MergeSemantics(
      child: Row(
        spacing: Space.x8,
        children: [
          Text(
            medalOf(place) ?? '$place',
            semanticsLabel: '$place',
            style: style,
          ),
          ExcludeSemantics(child: avatar),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          Text(
            points,
            style: GameType.body(
              FontSizes.label,
              weight: GameFonts.extraBold,
            ).copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}
