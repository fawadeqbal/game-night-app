import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Every corner radius token on a sample box, named, so a change to a token
/// shows up here before it shows up on a screen.
Widget radiiUseCase(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  const radii = {
    'pill': Radii.pill,
    'sheet': Radii.sheet,
    'card': Radii.card,
    'hero': Radii.hero,
    'button': Radii.button,
    'input': Radii.input,
    'chip': Radii.chip,
    'buttonSmall': Radii.buttonSmall,
  };
  return Center(
    child: GameCard(
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          for (final MapEntry(key: name, value: r) in radii.entries)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(r),
                  ),
                ),
                const SizedBox(height: 4),
                Text('$name ${r.toStringAsFixed(0)}'),
              ],
            ),
        ],
      ),
    ),
  );
}
