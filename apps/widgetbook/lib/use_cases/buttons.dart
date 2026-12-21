import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

void _tap() {}

Widget _column(List<Widget> children) => Center(
  child: SizedBox(
    width: 340,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x16,
      children: children,
    ),
  ),
);

/// Every `.btn` kind, plus a disabled one.
Widget gameButtonsUseCase(BuildContext context) => _column([
  for (final kind in GameButtonKind.values)
    GameButton(label: kind.name, kind: kind, onPressed: _tap),
  const GameButton(label: 'disabled', onPressed: null),
]);

/// Every big home button on the current board.
Widget bigButtonsUseCase(BuildContext context) => _column([
  for (final kind in BigButtonKind.values)
    BigButton(
      kind: kind,
      title: kind.name,
      subtitle: kind == BigButtonKind.join ? 'Enter a code' : null,
      onPressed: _tap,
    ),
]);
