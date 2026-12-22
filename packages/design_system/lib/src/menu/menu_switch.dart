import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.mt`: a choice to flip without leaving the menu.
class MenuSwitch extends StatelessWidget {
  const MenuSwitch({
    required this.icon,
    required this.label,
    required this.isOn,
    required this.onPressed,
    super.key,
  });

  final GameIconData icon;
  final String label;
  final bool isOn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      toggled: isOn,
      child: Pressable(
        label: label,
        onTap: onPressed,
        builder: (context, {required pressed}) => Container(
          constraints: const BoxConstraints(minHeight: HitTarget.button),
          padding: const EdgeInsets.all(Space.x8),
          decoration: BoxDecoration(
            color: isOn ? mixOklab(c.accent, c.soft, .14) : c.soft,
            borderRadius: BorderRadius.circular(14),
            border: isOn
                ? Border.all(color: mixOklab(c.accent, c.line, .45), width: 1.5)
                : Border.all(color: c.line),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 7,
            children: [
              GameIcon(icon, size: 19, color: c.ink),
              Flexible(
                child: Text(
                  label,
                  style: GameType.body(
                    FontSizes.body,
                    weight: GameFonts.extraBold,
                  ).copyWith(color: c.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
