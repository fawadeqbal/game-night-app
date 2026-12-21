import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fonts.dart';
import 'helpers/pixels.dart';

/// The plain tile icon in tools/tokens/extract_components.py: a 16/24
/// rounded square in the icon colour.
class _Square extends StatelessWidget {
  const _Square();

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final size = icon.size!;
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: Container(
          width: size * 16 / 24,
          height: size * 16 / 24,
          decoration: BoxDecoration(
            color: icon.color,
            borderRadius: BorderRadius.circular(size * 3 / 24),
          ),
        ),
      ),
    );
  }
}

MenuTile _tile(String label, {Color? color}) => MenuTile(
  icon: const _Square(),
  label: label,
  iconColor: color,
  onPressed: () {},
);

/// The web samples in tools/tokens/extract_components.py, as widgets, with
/// the box each was shot in.
final _samples = <String, (Widget, Size)>{
  'card': (
    const SizedBox(
      width: 300,
      child: GameCard(child: Text('Come back tomorrow for more coins.')),
    ),
    const Size(340, 150),
  ),
  'sheet': (
    GameSheet(
      title: 'Settings',
      onClose: () {},
      child: const Text('Sound and music are on.'),
    ),
    const Size(340, 220),
  ),
  'toast_ok': (
    const ToastCard(message: 'Link copied', kind: ToastKind.ok),
    const Size(340, 100),
  ),
  'toast_err': (
    const ToastCard(message: "You're offline", kind: ToastKind.error),
    const Size(340, 100),
  ),
  'toast_info': (
    const ToastCard(message: 'New season starts', kind: ToastKind.info),
    const Size(340, 100),
  ),
  'tiles': (
    TileGrid(
      children: [
        _tile('Shop', color: GameColors.gold),
        _tile('Friends'),
        _tile('Clubs'),
      ],
    ),
    const Size(340, 150),
  ),
};

const _sets = [
  (Board.classic, Brightness.light),
  (Board.arcade, Brightness.dark),
  (Board.ocean, Brightness.dark),
];

void main() {
  setUpAll(loadGameFonts);

  for (final MapEntry(key: name, value: (widget, size)) in _samples.entries) {
    for (final (board, mode) in _sets) {
      testWidgets('$name on ${board.name} ${mode.name} matches the web', (
        tester,
      ) async {
        final diff = await diffAgainstWeb(
          tester,
          child: widget,
          board: board,
          mode: mode,
          size: size,
          reference:
              'test/fixtures/components/${name}__${board.name}_${mode.name}.png',
        );
        expect(diff.over, lessThan(.025), reason: '$diff');
        expect(diff.mean, lessThan(4), reason: '$diff');
      });
    }
  }
}
