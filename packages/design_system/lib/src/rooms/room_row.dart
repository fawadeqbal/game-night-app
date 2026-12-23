import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:gn_design_system/src/widgets/swipe_actions.dart';
import 'package:material_ui/material_ui.dart';

/// What a room is doing.
enum RoomMood { waiting, playing, finished }

/// `.room`: one of the player's own rooms, with what it is doing at the end.
class RoomRow extends StatelessWidget {
  const RoomRow({
    required this.name,
    required this.detail,
    required this.status,
    required this.mood,
    required this.onPressed,
    super.key,
  });

  final String name;
  final String detail;
  final String status;
  final RoomMood mood;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (fill, ink) = switch (mood) {
      RoomMood.waiting => (mixOklab(c.accent, c.soft, .25), c.ink),
      RoomMood.playing => (GameColors.gold, GameColors.goldInk),
      RoomMood.finished => (c.line, c.muted),
    };
    final isLarge = isLargeText(context);
    final radius = SwipeActions.radiusOf(context, Radii.button);
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: TallScript.gap(context, Space.x4),
      children: [
        Text(
          name,
          maxLines: isLarge ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: GameType.body(
            FontSizes.base,
            weight: GameFonts.bold,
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
    );
    final chip = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x10,
        vertical: Space.x2,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        status,
        style: GameType.body(
          FontSizes.label,
          weight: GameFonts.black,
        ).copyWith(color: ink),
      ),
    );
    return Pressable(
      label: '$name. $detail. $status',
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x14,
          vertical: Space.x12,
        ),
        decoration: BoxDecoration(
          color: pressed ? c.line : c.soft,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: isLarge
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TallScript.gap(context, Space.x8),
                children: [about, chip],
              )
            : Row(
                spacing: Space.x10,
                children: [
                  Expanded(child: about),
                  chip,
                ],
              ),
      ),
    );
  }
}
