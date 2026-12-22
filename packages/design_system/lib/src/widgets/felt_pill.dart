import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.rsa`: a round, quiet button right on the page, such as Share.
class FeltPill extends StatelessWidget {
  const FeltPill({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.spokenLabel,
    super.key,
  });

  final String label;

  /// Read out instead of [label].
  final String? spokenLabel;
  final Widget icon;
  final VoidCallback onPressed;

  static const _rim = Color(0x24FFFFFF);
  static const double _iconSize = 19;
  static const double _labelSize = 15;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Radii.pill);
    return Pressable(
      label: spokenLabel ?? label,
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: HitTarget.button),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x16,
            vertical: Space.x8,
          ),
          decoration: BoxDecoration(
            color: GameColors.of(context).shade.withValues(alpha: .45),
            borderRadius: radius,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: _rim),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 7,
            children: [
              IconTheme.merge(
                data: const IconThemeData(
                  color: GameColors.onFelt,
                  size: _iconSize,
                ),
                child: icon,
              ),
              Flexible(
                child: Text(
                  label,
                  style: GameType.body(
                    _labelSize,
                    weight: GameFonts.black,
                  ).copyWith(color: GameColors.onFelt),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
