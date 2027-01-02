import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// The wind from still air to a strong one, and how far the target is.
Widget archeryWindUseCase(BuildContext context) => const OnFelt(
  children: [
    WindPill(across: 0, speed: 'No wind', distance: '15 m'),
    WindPill(across: -1.4, speed: '1.4 m/s', distance: '25 m'),
    WindPill(across: 4.8, speed: '4.8 m/s', distance: '90 m'),
  ],
);

/// What to do with the bow, and the vanes of everyone's arrows.
Widget archerySignsUseCase(BuildContext context) => const OnFelt(
  children: [
    HintPill(
      title: 'Drag to aim',
      detail: 'Then pull the bar down',
      isMine: true,
      picture: TargetFace(),
    ),
    Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x16,
      children: [
        ArrowVanes(0, size: 30),
        ArrowVanes(1, size: 30),
        ArrowVanes(2, size: 30),
        ArrowVanes(3, size: 30),
        SightRing(),
      ],
    ),
  ],
);

/// The bar that draws the bow: at rest, half way, all the way, and when it is
/// someone else's turn.
Widget archeryBarUseCase(BuildContext context) => OnFelt(
  children: [
    SizedBox(
      height: 300,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final pull in const [0.0, .5, 1.0])
            ArcheryDrawBar(pull: pull, onPull: (_) {}),
          const ArcheryDrawBar(pull: 0),
        ],
      ),
    ),
  ],
);
