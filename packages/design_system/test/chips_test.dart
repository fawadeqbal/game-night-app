import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fonts.dart';
import 'helpers/pixels.dart';

/// The web samples in tools/tokens/extract_components.py, as widgets.
final _samples = <String, Widget>{
  'coins': const AmountChip(amount: 12345),
  'coins_big': const AmountChip(amount: 12399),
  'gems': const AmountChip(amount: 48, kind: AmountChipKind.gems),
  'coins_light': const AmountChip(
    amount: 1250,
    kind: AmountChipKind.coinsOnLight,
  ),
  'gems_light': const AmountChip(amount: 48, kind: AmountChipKind.gemsOnLight),
  'xp': const XpBar(progress: .6),
  'avatar': const Padding(
    padding: EdgeInsets.all(5),
    child: GameAvatar(name: 'Fawad', color: Color(0xFF2EC4B6)),
  ),
  'avatar_ring': const Padding(
    padding: EdgeInsets.all(5),
    child: GameAvatar(
      name: 'Sara',
      color: Color(0xFFFF8FA3),
      size: 56,
      ring: AvatarRing.gold,
    ),
  ),
};

const _sets = [
  (Board.classic, Brightness.light),
  (Board.arcade, Brightness.dark),
  (Board.ocean, Brightness.dark),
];

void main() {
  setUpAll(loadGameFonts);

  for (final MapEntry(key: name, value: widget) in _samples.entries) {
    for (final (board, mode) in _sets) {
      testWidgets('$name on ${board.name} ${mode.name} matches the web', (
        tester,
      ) async {
        final diff = await diffAgainstWeb(
          tester,
          child: widget,
          board: board,
          mode: mode,
          reference:
              'test/fixtures/components/${name}__${board.name}_${mode.name}.png',
        );
        expect(diff.over, lessThan(.025), reason: '$diff');
        expect(diff.mean, lessThan(4), reason: '$diff');
      });
    }
  }

  testWidgets('count badges cap at 99+', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: const Center(child: CountBadge(count: 120)),
      ),
    );
    expect(find.text('99+'), findsOneWidget);
  });

  testWidgets('amounts read out in full to screen readers', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: const Center(child: AmountChip(amount: 12399)),
      ),
    );
    expect(find.text('12.3K'), findsOneWidget);
    expect(find.bySemanticsLabel('12399 coins'), findsOneWidget);
  });
}
