import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/widgets/card_text.dart';
import 'package:gn_design_system/src/widgets/game_button.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before something that can't be undone. True when the player goes on.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  required String cancel,
}) async =>
    await showGameSheet<bool>(
      context,
      builder: (context) => GameSheet(
        title: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x10,
          children: [
            Lead(body),
            GameButton(
              label: action,
              kind: GameButtonKind.danger,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            GameButton(
              label: cancel,
              kind: GameButtonKind.soft,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    ) ??
    false;
