import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/looks/avatar_frame.dart';
import 'package:gn_design_system/src/profile/profile_tiles.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:gn_design_system/src/widgets/icon_buttons.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// A button on the [ProfileHead], and what a screen reader says.
typedef HeadButton = ({String label, VoidCallback onPressed});

/// `.hero`: the top of a profile, with the photo, the name and what goes with
/// it, then the [wealth] along the bottom.
class ProfileHead extends StatelessWidget {
  const ProfileHead({
    required this.avatar,
    required this.name,
    required this.tags,
    required this.wealth,
    this.detail,
    this.onPhoto,
    this.onName,
    this.children = const [],
    super.key,
  });

  /// [avatarSize] wide, with [ring].
  final Widget avatar;
  final String name;

  /// The level, the tier, the club and medals.
  final List<Widget> tags;

  /// Three [WealthCell]s.
  final List<Widget> wealth;

  /// Such as when they last played.
  final String? detail;

  /// For the player's own.
  final HeadButton? onPhoto;
  final HeadButton? onName;
  final List<Widget> children;

  static const double avatarSize = 84;
  static const ring = AvatarRing(GameColors.gold, 5);

  /// [ring], unless the player wears a [frame] of their own.
  static AvatarRing? ringFor(AvatarFrame frame) =>
      frame == AvatarFrame.none ? ring : null;
  static const double _camera = 32;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final onPhoto = this.onPhoto;
    final onName = this.onName;
    final isLarge = isLargeText(context);
    final who = Column(
      crossAxisAlignment: isLarge
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: Space.x4,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GameType.display(FontSizes.h1).copyWith(color: c.ink),
                ),
              ),
            ),
            if (onName != null)
              GameIconButton(
                icon: const GameIcon(GameIcons.pen),
                label: onName.label,
                onPressed: onName.onPressed,
              ),
          ],
        ),
        Wrap(spacing: Space.x6, runSpacing: Space.x6, children: tags),
        if (detail case final detail?)
          Text(
            detail,
            style: GameType.body(
              FontSizes.dock,
              weight: GameFonts.extraBold,
            ).copyWith(color: c.muted),
          ),
      ],
    );
    final photo = Padding(
      padding: EdgeInsets.all(ring.width),
      child: onPhoto == null
          ? ExcludeSemantics(child: avatar)
          : Pressable(
              label: onPhoto.label,
              onTap: onPhoto.onPressed,
              builder: (context, {required pressed}) => Stack(
                clipBehavior: Clip.none,
                children: [
                  avatar,
                  PositionedDirectional(
                    end: -4,
                    bottom: -2,
                    child: Container(
                      width: _camera,
                      height: _camera,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.card, width: 3),
                      ),
                      child: GameIcon(
                        GameIcons.CAM,
                        size: 16,
                        color: c.accentInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
    return GameCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(Space.x16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x12,
              children: [
                if (isLarge)
                  Column(spacing: Space.x10, children: [photo, who])
                else
                  Row(
                    spacing: Space.x14,
                    children: [
                      photo,
                      Expanded(child: who),
                    ],
                  ),
                ...children,
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.tileEdge)),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (at, cell) in wealth.indexed) ...[
                    if (at > 0)
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: c.tileEdge,
                      ),
                    Expanded(child: cell),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `.lvchip`: something about the player, under the name.
class HeadTag extends StatelessWidget {
  const HeadTag(this.label, {this.icon, this.emoji, super.key});

  final String label;
  final GameIconData? icon;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x10,
        vertical: Space.x3,
      ),
      decoration: BoxDecoration(
        color: mixOklab(GameColors.gold, c.card, .1),
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: mixOklab(GameColors.gold, c.card, .45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x4,
        children: [
          if (icon case final icon?)
            GameIcon(icon, size: 14, color: c.goldText),
          if (emoji case final emoji?)
            ExcludeSemantics(
              child: Text(emoji, style: GameType.body(FontSizes.label)),
            ),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GameType.body(
                FontSizes.label,
                weight: GameFonts.black,
              ).copyWith(color: c.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// `.hw`: coins, gems, or how rich the player is.
class WealthCell extends StatelessWidget {
  const WealthCell({
    required this.icon,
    required this.value,
    required this.label,
    this.spokenLabel,
    this.isGold = false,
    this.onPressed,
    super.key,
  });

  final Widget icon;
  final String value;
  final String label;
  final String? spokenLabel;
  final bool isGold;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final words = [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: GameType.display(FontSizes.titleL)
              .copyWith(color: isGold ? c.goldText : c.ink),
        ),
      ),
      Text(
        label,
        textAlign: TextAlign.center,
        style: GameType.body(
          FontSizes.chip,
          weight: GameFonts.extraBold,
          height: 1.15,
        ).copyWith(color: c.muted),
      ),
    ];
    final cell = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: HitTarget.mainButton),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x6,
          vertical: Space.x10,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Space.x2,
          children: [icon, ...words],
        ),
      ),
    );
    final said = spokenLabel ?? '$label, $value';
    final onPressed = this.onPressed;
    return onPressed == null
        ? Semantics(
            label: said,
            container: true,
            excludeSemantics: true,
            child: cell,
          )
        : Pressable(
            label: said,
            onTap: onPressed,
            builder: (context, {required pressed}) => ColoredBox(
              color: pressed
                  ? mixOklab(GameColors.gold, c.card, .08)
                  : c.card.withValues(alpha: 0),
              child: cell,
            ),
          );
  }
}
