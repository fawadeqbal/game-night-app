import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

void _tap() {}

Widget _onFelt(Widget child) => Stack(
  children: [
    const Positioned.fill(child: Felt()),
    Center(
      child: Padding(padding: const EdgeInsets.all(Space.x16), child: child),
    ),
  ],
);

/// A `.card` with a line of text.
Widget cardUseCase(BuildContext context) =>
    _onFelt(const GameCard(child: Text('Come back tomorrow for more coins.')));

/// A `.sheetm` as it sits on screen, plus a button that opens one.
Widget sheetUseCase(BuildContext context) => _onFelt(
  Column(
    mainAxisSize: MainAxisSize.min,
    spacing: Space.x16,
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
  ),
);

/// Every toast kind.
Widget toastsUseCase(BuildContext context) => _onFelt(
  const Column(
    mainAxisSize: MainAxisSize.min,
    spacing: Space.x12,
    children: [
      ToastCard(message: 'Link copied', kind: ToastKind.ok),
      ToastCard(message: "You're offline", kind: ToastKind.error),
      ToastCard(message: 'New season starts', kind: ToastKind.info),
    ],
  ),
);

/// The menu tiles, three across, one with a badge, plus the top bar.
Widget tilesUseCase(BuildContext context) => _onFelt(
  const Column(
    mainAxisSize: MainAxisSize.min,
    spacing: Space.x16,
    children: [
      TopBar(
        title: 'Game Night',
        actions: [FeltButton(label: 'Settings', onPressed: _tap)],
      ),
      TileGrid(
        children: [
          MenuTile(
            icon: Text('🛍'),
            label: 'Shop',
            iconColor: GameColors.gold,
            onPressed: _tap,
            badge: CountBadge(count: 3),
          ),
          MenuTile(icon: Text('👥'), label: 'Friends', onPressed: _tap),
          MenuTile(icon: Text('🏆'), label: 'Clubs', onPressed: _tap),
        ],
      ),
    ],
  ),
);
