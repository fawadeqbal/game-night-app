import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

void _tap() {}

/// A `.card` with a line of text.
Widget cardUseCase(BuildContext context) => const OnFelt(
  children: [GameCard(child: Text('Come back tomorrow for more coins.'))],
);

/// A `.sheetm` as it sits on screen, plus a button that opens one.
Widget sheetUseCase(BuildContext context) => OnFelt(
  children: [
    const GameSheet(
      title: 'Settings',
      onClose: _tap,
      child: Text('Sound and music are on.'),
    ),
    GameButton(
      label: 'Open a sheet',
      onPressed: () => showGameSheet<void>(
        context,
        builder: (context) => GameSheet(
          title: 'Settings',
          onClose: () => Navigator.of(context).pop(),
          child: const Text('Sound and music are on.'),
        ),
      ),
    ),
  ],
);

/// What a card shows while it loads, when it is empty and when it failed.
Widget statesUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(child: LoadingArea(height: 84)),
    GameCard(
      child: StatePanel(
        icon: Icon(Icons.group),
        message: 'No friends yet. Share your code to add one.',
      ),
    ),
    GameCard(
      child: StatePanel(
        icon: Icon(Icons.cloud_off),
        message: "You're offline. You can still play the computer.",
        isError: true,
        actionLabel: 'Try again',
        onAction: _tap,
      ),
    ),
  ],
);

/// Every toast kind.
Widget toastsUseCase(BuildContext context) => OnFelt(
  children: [
    const ToastCard(message: 'Link copied', kind: ToastKind.ok),
    const ToastCard(message: "You're offline", kind: ToastKind.error),
    const ToastCard(message: 'New season starts', kind: ToastKind.info),
    ToastCard(
      message: 'Notification deleted',
      kind: ToastKind.info,
      actionLabel: 'Undo',
      onAction: () {},
    ),
  ],
);

/// The menu tiles, three across, one with a badge, plus the top bar.
Widget tilesUseCase(BuildContext context) => const OnFelt(
  children: [
    TopBar(
      title: 'Game Night',
      actions: [FeltButton(label: 'Settings', onPressed: _tap)],
    ),
    TileGrid(
      children: [
        MenuTile(
          icon: Icon(Icons.shopping_bag),
          label: 'Shop',
          iconColor: GameColors.gold,
          onPressed: _tap,
          badge: CountBadge(count: 3),
        ),
        MenuTile(icon: Icon(Icons.group), label: 'Friends', onPressed: _tap),
        MenuTile(
          icon: Icon(Icons.emoji_events),
          label: 'Clubs',
          onPressed: _tap,
        ),
      ],
    ),
  ],
);

/// Offline, and back.
Widget connectionUseCase(BuildContext context) => const Column(
  children: [
    ConnectionBar(text: "You're offline. Reconnecting…"),
    ConnectionBar(text: 'Back online', isBack: true),
  ],
);
