import 'package:gn_design_system/src/board/felt.dart';
import 'package:gn_design_system/src/brand/brand_mark.dart';
import 'package:gn_design_system/src/brand/logo_color.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/choices.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The logo in each of its colours, on the player's board, one of them chosen.
class LogoColorField extends StatelessWidget {
  const LogoColorField({
    required this.label,
    required this.names,
    required this.value,
    required this.onChanged,
    this.note,
    super.key,
  });

  final String label;
  final Map<LogoColor, String> names;
  final LogoColor value;
  final ValueChanged<LogoColor> onChanged;
  final String? note;

  @override
  Widget build(BuildContext context) => LabeledField(
    label: label,
    note: note,
    gap: Space.x12,
    child: Wrap(
      spacing: Space.x8,
      runSpacing: Space.x10,
      children: [
        for (final MapEntry(key: color, value: name) in names.entries)
          _Choice(
            color,
            name,
            isChosen: color == value,
            onTap: () => color == value ? null : onChanged(color),
          ),
      ],
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice(
    this.color,
    this.name, {
    required this.isChosen,
    required this.onTap,
  });

  final LogoColor color;
  final String name;
  final bool isChosen;
  final VoidCallback onTap;

  static const double _size = 58;

  /// Four next to each other on a phone, so all eight are two even rows.
  static const double _width = 68;

  /// Room for the ring, so nothing moves when another is chosen.
  static const double _ring = 3;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      child: Pressable(
        label: name,
        onTap: onTap,
        builder: (context, {required pressed}) => ConstrainedBox(
          constraints: const BoxConstraints(minWidth: _width),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x4,
            children: [
              Transform.scale(
                scale: pressed ? .95 : 1,
                child: Container(
                  width: _size,
                  height: _size,
                  padding: const EdgeInsets.all(_ring + Space.x2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      Radii.chip + _ring + Space.x2,
                    ),
                    border: isChosen
                        ? Border.all(color: c.accentText, width: _ring)
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.chip),
                    child: Felt(
                      child: Center(child: BrandMark(size: 36, color: color)),
                    ),
                  ),
                ),
              ),
              Text(
                name,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.small,
                  weight: isChosen ? GameFonts.black : GameFonts.bold,
                ).copyWith(color: isChosen ? c.accentText : c.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
