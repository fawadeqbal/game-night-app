import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.oroom`: a room anyone can join. A tap on it shows more, and [action]
/// goes straight in.
class OpenRoomCard extends StatelessWidget {
  const OpenRoomCard({
    required this.picture,
    required this.name,
    required this.detail,
    required this.rules,
    required this.seats,
    required this.seatsLabel,
    required this.stake,
    required this.action,
    required this.onPressed,
    this.isFree = false,
    super.key,
  });

  final Widget picture;
  final String name;

  /// The game and who made the room.
  final String detail;
  final String rules;

  /// Such as "2/4", and [seatsLabel] to read out.
  final String seats;
  final String seatsLabel;

  /// What it costs to play.
  final Widget stake;
  final bool isFree;

  /// A `RowButton`.
  final Widget action;
  final VoidCallback onPressed;

  static const double _pictureWidth = 64;
  static const double _pictureHeight = 52;
  static const double _radius = 18;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isLarge = isLargeText(context);
    final price = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x8,
        vertical: Space.x2,
      ),
      decoration: BoxDecoration(
        color: isFree ? c.soft : mixOklab(GameColors.gold, c.card, .3),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: DefaultTextStyle.merge(
        style: GameType.body(
          FontSizes.small,
          weight: GameFonts.black,
        ).copyWith(color: isFree ? c.muted : c.ink),
        child: stake,
      ),
    );
    final free = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x4,
      children: [
        GameIcon(GameIcons.friends, size: 15, color: c.muted),
        Text(
          seats,
          semanticsLabel: seatsLabel,
          style: GameType.body(
            FontSizes.dock,
            weight: GameFonts.black,
          ).copyWith(color: c.muted),
        ),
      ],
    );
    return Pressable(
      label: name,
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        padding: const EdgeInsets.all(Space.x10),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: Shadows.soft,
        ),
        child: Row(
          spacing: Space.x12,
          children: [
            if (!isLarge)
              Container(
                width: _pictureWidth,
                height: _pictureHeight,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: c.soft,
                  borderRadius: BorderRadius.circular(Radii.chip),
                ),
                child: picture,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  _line(name, FontSizes.title, GameFonts.bold, c.ink),
                  _line(detail, FontSizes.dock, GameFonts.extraBold, c.muted),
                  _line(rules, FontSizes.small, GameFonts.bold, c.muted),
                  if (isLarge) ...[free, price],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: Space.x4,
              children: [
                if (!isLarge) Row(spacing: Space.x6, children: [free, price]),
                action,
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _line(
    String text,
    double size,
    FontWeight weight,
    Color color,
  ) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: GameType.body(size, weight: weight).copyWith(color: color),
  );
}
