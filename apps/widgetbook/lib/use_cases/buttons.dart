import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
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
  GameCard(
    child: Column(
      spacing: Space.x12,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The rest are in the lobby's use cases.
        for (final kind in GameButtonKind.values.take(7))
          GameButton(label: kind.name, kind: kind, onPressed: _tap),
        const GameButton(label: 'disabled', onPressed: null),
      ],
    ),
  ),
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

/// The round icon button on a card, as it is used, and the buttons that sit on the felt.
Widget iconButtonsUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: GameIconButton(
        label: 'Close',
        icon: Icon(Icons.close),
        onPressed: _tap,
      ),
    ),
    FeltButton(label: 'Settings', onPressed: _tap),
    FeltButton(label: 'Share', icon: Icon(Icons.share), onPressed: _tap),
  ],
);
