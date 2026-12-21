import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fonts.dart';
import 'helpers/pixels.dart';

void _tap() {}

/// The web samples in tools/tokens/extract_components.py, as widgets.
final _samples = <String, Widget>{
  'btn': const GameButton(label: 'Play now', onPressed: _tap),
  'btn_gold': const GameButton(
    label: 'Collect',
    kind: GameButtonKind.gold,
    onPressed: _tap,
  ),
  'btn_soft': const GameButton(
    label: 'Maybe later',
    kind: GameButtonKind.soft,
    onPressed: _tap,
  ),
  'btn_sec': const GameButton(
    label: 'Cancel',
    kind: GameButtonKind.secondary,
    onPressed: _tap,
  ),
  'btn_danger': const GameButton(
    label: 'Leave game',
    kind: GameButtonKind.danger,
    onPressed: _tap,
  ),
  'btn_disabled': const GameButton(label: 'Play now', onPressed: null),
  'mbtn_play': const BigButton(
    kind: BigButtonKind.play,
    title: 'Play',
    onPressed: _tap,
  ),
  'mbtn_quick': const BigButton(
    kind: BigButtonKind.quick,
    title: 'Quick',
    onPressed: _tap,
  ),
  'mbtn_ranked': const BigButton(
    kind: BigButtonKind.ranked,
    title: 'Ranked',
    onPressed: _tap,
  ),
  'mbtn_cpu': const BigButton(
    kind: BigButtonKind.cpu,
    title: 'vs CPU',
    onPressed: _tap,
  ),
  'mbtn_join': const BigButton(
    kind: BigButtonKind.join,
    title: 'Join',
    subtitle: 'Enter a code',
    onPressed: _tap,
  ),
  'mbtn_off': const BigButton(
    kind: BigButtonKind.off,
    title: 'Rooms',
    onPressed: _tap,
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
        // Text can land half a pixel apart (Chrome keeps fractional line
        // boxes); anything more shows up well above these limits.
        expect(diff.over, lessThan(.025), reason: '$diff');
        expect(diff.mean, lessThan(4), reason: '$diff');
      });
    }
  }
}
