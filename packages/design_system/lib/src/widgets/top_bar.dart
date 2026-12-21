import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.top`: the brand on the left, round actions on the right, on the felt.
class TopBar extends StatelessWidget {
  const TopBar({
    required this.title,
    this.logo,
    this.actions = const [],
    super.key,
  });

  final String title;
  final Widget? logo;
  final List<Widget> actions;

  static const titleShadow = Shadow(
    offset: Offset(0, 3),
    color: Color(0x33000000),
  );

  @override
  Widget build(BuildContext context) {
    final phone = isPhone(context);
    final width = MediaQuery.sizeOf(context).width;
    final insets = MediaQuery.paddingOf(context);
    final side = phone ? Space.x12 : (width * .04).clamp(16.0, double.infinity);
    final size = phone ? 22.0 : (width * .034).clamp(24.0, 30.0);
    return Padding(
      // Clear of the notch and rounded corners, with the felt running under.
      padding: EdgeInsets.fromLTRB(
        side + insets.left,
        Space.x12 + insets.top,
        side + insets.right,
        Space.x12,
      ),
      child: Row(
        spacing: phone ? Space.x8 : Space.x12,
        children: [
          Expanded(
            child: Row(
              spacing: phone ? Space.x8 : Space.x10,
              children: [
                if (logo != null)
                  SizedBox.square(dimension: phone ? 34 : 40, child: logo),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: GameType.display(size).copyWith(
                      color: GameColors.onFelt,
                      shadows: const [titleShadow],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(spacing: phone ? Space.x6 : Space.x8, children: actions),
        ],
      ),
    );
  }
}
