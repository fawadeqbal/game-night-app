import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// What kind of game it was (`.rsmode`); [gold] for ranked and tournaments.
class ResultTag extends StatelessWidget {
  const ResultTag({
    required this.label,
    this.icon,
    this.detail,
    this.gold = false,
    super.key,
  });

  final String label;
  final Widget? icon;

  /// A second line, such as the tournament round.
  final String? detail;
  final bool gold;

  static const _rim = Color(0x24FFFFFF);

  @override
  Widget build(BuildContext context) {
    final ink = gold ? GameColors.goldInk : GameColors.onFelt;
    final radius = BorderRadius.circular(14);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * .45,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 4, 11, 4),
        decoration: BoxDecoration(
          color: gold
              ? GameColors.gold
              : GameColors.of(context).shade.withValues(alpha: .5),
          borderRadius: radius,
          boxShadow: gold ? [cssShadow(0, 2, 0, GameColors.goldEdge)] : null,
        ),
        foregroundDecoration: gold
            ? null
            : BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: _rim),
              ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            if (icon != null)
              Opacity(
                opacity: .9,
                child: IconTheme.merge(
                  data: IconThemeData(color: ink, size: 16),
                  child: icon!,
                ),
              ),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      12,
                      weight: GameFonts.black,
                      height: 1.15,
                    ).copyWith(letterSpacing: .72, color: ink),
                  ),
                  if (detail != null)
                    Opacity(
                      opacity: .85,
                      child: Text(
                        detail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GameType.body(
                          12,
                          weight: GameFonts.extraBold,
                          height: 1.15,
                        ).copyWith(color: ink),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small fact under the podium (`.shchips`): the length, the room code,
/// or a button such as Rules when [onPressed] is set.
class ResultChip extends StatelessWidget {
  const ResultChip({
    required this.label,
    this.icon,
    this.onPressed,
    this.selected = false,
    super.key,
  });

  final String label;
  final Widget? icon;
  final VoidCallback? onPressed;

  /// Its panel is open.
  final bool selected;

  static const _open = Color(0x33FFFFFF);
  static const _rim = Color(0x1AFFFFFF);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Radii.pill);
    final chip = Container(
      constraints: const BoxConstraints(minHeight: 30),
      padding: const EdgeInsets.fromLTRB(8, 3, 11, 3),
      decoration: BoxDecoration(
        color: selected
            ? _open
            : GameColors.of(context).shade.withValues(alpha: .45),
        borderRadius: radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: _rim),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          if (icon != null)
            Opacity(
              opacity: .85,
              child: IconTheme.merge(
                data: const IconThemeData(color: GameColors.onFelt, size: 15),
                child: icon!,
              ),
            ),
          Flexible(
            child: Text(
              label,
              style: GameType.body(
                13,
                weight: GameFonts.extraBold,
                height: 1.2,
              ).copyWith(color: GameColors.onFelt),
            ),
          ),
        ],
      ),
    );
    if (onPressed == null) return chip;
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => chip,
    );
  }
}
