import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// How to do what is on the board, over it. As high as its place, whatever
/// the [text]: long words get smaller before anything is cut.
class HintStrip extends StatelessWidget {
  const HintStrip(this.text, {this.icon = GameIcons.playHand, super.key});

  final String text;
  final GameIconData icon;

  static const _fill = Color(0x47000000);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.x12,
      vertical: Space.x4,
    ),
    decoration: BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      spacing: Space.x10,
      children: [
        GameIcon(icon, size: 24, color: GameColors.gold),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: box.maxWidth,
                child: Text(
                  text,
                  style: GameType.body(
                    FontSizes.body,
                    weight: GameFonts.extraBold,
                    height: TallScript.of(context) ? 1.7 : 1.25,
                  ).copyWith(color: GameColors.onFelt),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
