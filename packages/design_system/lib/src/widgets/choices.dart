import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/form_notes.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// A setting with its name above, and what it does under it when the name
/// doesn't say it.
class LabeledField extends StatelessWidget {
  const LabeledField({
    required this.label,
    required this.child,
    this.note,
    this.isLarge = false,
    this.gap = Space.x8,
    super.key,
  });

  final String label;
  final Widget child;
  final String? note;

  /// `.field`, in a sheet or a step. Otherwise `label.f`, in a list.
  final bool isLarge;

  /// Between the name and the [child].
  final double gap;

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
              isLarge ? FontSizes.base : FontSizes.bodyL,
              weight: GameFonts.extraBold,
            ).copyWith(color: GameColors.of(context).ink),
          ),
        ),
        SizedBox(height: gap),
        child,
        if (note case final note?)
          Padding(
            padding: const EdgeInsets.only(top: Space.x4),
            child: SmallNote(note),
          ),
      ],
    ),
  );
}

/// `.chips` with their name: a few values, one of them chosen.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.note,
    this.isLarge = false,
    super.key,
  });

  final String label;
  final Map<T, String> options;

  /// Null while it isn't known.
  final T? value;
  final ValueChanged<T> onChanged;
  final String? note;
  final bool isLarge;

  @override
  Widget build(BuildContext context) => LabeledField(
    label: label,
    note: note,
    isLarge: isLarge,
    gap: isLarge ? Space.x6 : Space.x12,
    child: ChoiceChips(options: options, value: value, onChanged: onChanged),
  );
}

/// The chips of a [ChoiceField] alone.
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Map<T, String> options;

  /// Null when none is chosen.
  final T? value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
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
  );
}

/// `.pubc`: two values side by side, each with its icon.
class SplitChoice<T> extends StatelessWidget {
  const SplitChoice({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Map<T, (GameIconData, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.x8,
    children: [
      for (final MapEntry(:key, value: (icon, name)) in options.entries)
        Expanded(
          child: _Choice(
            name,
            icon: icon,
            isChosen: key == value,
            onTap: () => key == value ? null : onChanged(key),
          ),
        ),
    ],
  );
}

/// `.seg`: two or three values in one box, the chosen one raised.
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.x4),
      decoration: BoxDecoration(
        color: c.line,
        borderRadius: BorderRadius.circular(Radii.button),
      ),
      child: Wrap(
        spacing: Space.x2,
        children: [
          for (final MapEntry(:key, value: name) in options.entries)
            Semantics(
              inMutuallyExclusiveGroup: true,
              checked: key == value,
              child: Pressable(
                label: name,
                onTap: () => key == value ? null : onChanged(key),
                builder: (context, {required pressed}) => Container(
                  margin: const EdgeInsets.symmetric(vertical: Space.x4),
                  constraints: const BoxConstraints(minHeight: HitTarget.link),
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.x16,
                    vertical: Space.x6,
                  ),
                  decoration: key == value
                      ? BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(
                            Radii.buttonSmall,
                          ),
                          boxShadow: [
                            cssShadow(0, 1, 3, const Color(0x33000000)),
                          ],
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
                      ).copyWith(color: c.ink),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice(
    this.name, {
    required this.isChosen,
    required this.onTap,
    this.icon,
  });

  final String name;
  final GameIconData? icon;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final ink = isChosen ? c.accentInk : c.ink;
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: Space.x6,
                children: [
                  if (icon case final icon?)
                    GameIcon(icon, size: 18, color: ink),
                  Flexible(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: GameType.body(
                        FontSizes.base,
                        weight: GameFonts.extraBold,
                      ).copyWith(color: ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
