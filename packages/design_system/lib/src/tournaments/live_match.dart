import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/card_text.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/pulse_dot.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.lives li`: a match of others that is being played. A tap watches it.
class LiveMatchRow extends StatelessWidget {
  const LiveMatchRow({
    required this.first,
    required this.second,
    required this.stage,
    required this.action,
    required this.onPressed,
    super.key,
  });

  final (Widget avatar, String name) first;
  final (Widget avatar, String name) second;
  final String stage;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    TextStyle text(double size, Color color) =>
        GameType.body(size, weight: GameFonts.extraBold).copyWith(color: color);
    Widget player((Widget, String) player) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x6,
      children: [
        player.$1,
        Flexible(
          child: Text(
            player.$2,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text(FontSizes.base, c.ink),
          ),
        ),
      ],
    );
    final button = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x12,
        vertical: Space.x6,
      ),
      decoration: BoxDecoration(
        color: GameColors.gold,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(action, style: text(FontSizes.body, GameColors.goldInk)),
    );
    final isLarge = isLargeText(context);
    return Pressable(
      label: '${first.$2}, ${second.$2}. $stage. $action',
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        padding: const EdgeInsets.all(Space.x10),
        decoration: BoxDecoration(
          color: pressed ? c.line : c.soft,
          borderRadius: BorderRadius.circular(Radii.button),
        ),
        child: Row(
          spacing: Space.x10,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TallScript.gap(context, Space.x6),
                children: [
                  player(first),
                  player(second),
                  Text(stage, style: text(FontSizes.small, c.muted)),
                  if (isLarge) button,
                ],
              ),
            ),
            if (!isLarge) button,
          ],
        ),
      ),
    );
  }
}

/// `.lhead`: the title over what is being played now.
class LiveTitle extends StatelessWidget {
  const LiveTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Space.x8,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: Space.x8),
        child: PulseDot(color: PulseDot.live, size: 10),
      ),
      Expanded(child: SectionTitle(text)),
    ],
  );
}
