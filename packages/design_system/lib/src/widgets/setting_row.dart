import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// `.gorow`: a setting with its choices beside it, or under it when they don't
/// fit.
class SettingRow extends StatelessWidget {
  const SettingRow({
    required this.icon,
    required this.label,
    required this.child,
    super.key,
  });

  final GameIconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Space.x6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Space.x10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x10,
            children: [
              GameIcon(icon, size: 22, color: c.muted),
              Flexible(
                child: Text(
                  label,
                  style: GameType.body(
                    FontSizes.base,
                    weight: GameFonts.extraBold,
                  ).copyWith(color: c.ink),
                ),
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}
