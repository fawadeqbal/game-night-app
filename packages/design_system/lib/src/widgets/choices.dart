import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/form.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `label.f` with `.chips`: a setting with a few values, one of them chosen.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.note,
    super.key,
  });

  final String label;
  final Map<T, String> options;

  /// Null while it isn't known.
  final T? value;
  final ValueChanged<T> onChanged;

  /// What it does, when the names don't say it.
  final String? note;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    explicitChildNodes: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: GameType.body(
              FontSizes.bodyL,
              weight: GameFonts.extraBold,
            ).copyWith(color: GameColors.of(context).ink),
          ),
        ),
        const SizedBox(height: Space.x12),
        Wrap(
          spacing: Space.x8,
          runSpacing: Space.x4,
          children: [
            for (final MapEntry(:key, value: name) in options.entries)
              _Choice(
                name,
                isChosen: key == value,
                onTap: () => key == value ? null : onChanged(key),
              ),
          ],
        ),
        if (note case final note?)
          Padding(
            padding: const EdgeInsets.only(top: Space.x4),
            child: SmallNote(note),
          ),
      ],
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice(this.name, {required this.isChosen, required this.onTap});

  final String name;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      child: Pressable(
        label: name,
        onTap: onTap,
        // The web's 44 px, inside a 48 px tap box.
        builder: (context, {required pressed}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.x2),
          child: Container(
            constraints: const BoxConstraints(
              minWidth: 52,
              minHeight: HitTarget.link,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: Space.x12,
              vertical: Space.x8,
            ),
            decoration: BoxDecoration(
              color: isChosen ? c.accent : c.line,
              borderRadius: BorderRadius.circular(Radii.button),
            ),
            foregroundDecoration: pressed
                ? BoxDecoration(
                    color: const Color(0x0F000000),
                    borderRadius: BorderRadius.circular(Radii.button),
                  )
                : null,
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                name,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.extraBold,
                ).copyWith(color: isChosen ? c.accentInk : c.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
