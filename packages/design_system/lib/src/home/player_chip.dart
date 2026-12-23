import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/looks/avatar_frame.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.pchip`: the player's face, name, level and how far to the next.
class PlayerChip extends StatelessWidget {
  const PlayerChip({
    required this.name,
    required this.onPressed,
    this.levelLabel,
    this.progress = 0,
    this.image,
    this.frame = AvatarFrame.none,
    super.key,
  });

  /// How far a finger may miss what is drawn, so that all of the top row is
  /// 48 px high.
  static const double reach = 3;

  final String name;

  /// Such as "Lv 24". Null until it is known.
  final String? levelLabel;

  /// Into the level, 0 to 1.
  final double progress;
  final ImageProvider? image;

  /// The one they wear, in place of the gold ring.
  final AvatarFrame frame;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isPhone = width <= Breakpoints.compact;
    final isTiny = width <= Breakpoints.tiny;
    return Pressable(
      label: levelLabel == null ? name : '$name, $levelLabel',
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        margin: const EdgeInsets.symmetric(vertical: reach),
        constraints: isTiny ? null : const BoxConstraints(maxWidth: 260),
        padding: isTiny
            ? const EdgeInsets.all(Space.x4)
            : EdgeInsetsDirectional.fromSTEB(
                Space.x4,
                Space.x4,
                isPhone ? Space.x8 : Space.x12,
                Space.x4,
              ),
        decoration: BoxDecoration(
          color: c.shade.withValues(alpha: pressed ? .7 : .46),
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
        foregroundDecoration: const InsetShine(
          radius: Radii.pill,
          color: Color(0x1AFFFFFF),
        ),
        child: Row(
          mainAxisSize: isTiny ? MainAxisSize.min : MainAxisSize.max,
          spacing: Space.x8,
          children: [
            RoomForFrame(
              frame: frame,
              size: isPhone ? 34 : 38,
              builder: (size) => GameAvatar(
                name: name,
                color: GameAvatar.colors.first,
                size: size,
                fontSize: FontSizes.title,
                ring: const AvatarRing(GameColors.gold, 2.5).unless(frame),
                frame: frame,
                image: image,
              ),
            ),
            if (!isTiny)
              Expanded(
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: _details(isPhone: isPhone),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _details({required bool isPhone}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Space.x3,
    children: [
      Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GameType.body(
          isPhone ? FontSizes.body : FontSizes.bodyL,
          weight: GameFonts.bold,
          height: 1.1,
        ).copyWith(color: GameColors.onFelt),
      ),
      if (levelLabel case final level?)
        // Next to a full wallet and the bell, there may not be room for all of
        // the level.
        LayoutBuilder(
          builder: (context, room) => Row(
            spacing: Space.x6,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.max(0, room.maxWidth - Space.x6),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: LevelTag(level, isSmall: true),
                ),
              ),
              Expanded(
                child: XpBar(
                  progress: progress,
                  height: 5,
                  maxWidth: double.infinity,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
