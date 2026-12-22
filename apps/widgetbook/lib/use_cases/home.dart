import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

void _nothing() {}

Widget homeCardsUseCase(BuildContext context) => const OnFelt(
  children: [
    SaveBanner(
      title: 'Save your progress',
      action: 'Save',
      hideLabel: 'Hide',
      onPressed: _nothing,
      onHide: _nothing,
    ),
    NewsCard(
      title: 'New game: Carrom',
      body: 'Play it with 2 or 4 friends.',
      hideLabel: 'Hide',
      onHide: _nothing,
    ),
    InviteBanner(
      title: 'Invite friends, you both win',
      action: 'Invite',
      onPressed: _nothing,
    ),
  ],
);

Widget continueCardsUseCase(BuildContext context) => OnFelt(
  children: [
    for (final kind in ContinueKind.values)
      ContinueCard(
        kind: kind,
        caption: kind.name,
        title: 'Double six',
        action: 'Open',
        onPressed: _nothing,
        cancelLabel: 'Cancel',
        onCancel: _nothing,
      ),
  ],
);

Widget homeSceneUseCase(BuildContext context) => const Stack(
  children: [
    Positioned.fill(child: Felt()),
    Positioned.fill(child: HomeScene(diceLabel: 'Roll for fun')),
  ],
);
