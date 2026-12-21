import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fonts.dart';
import 'helpers/pixels.dart';

/// The plain 22 px icon in tools/tokens/extract_components.py.
class _Square extends StatelessWidget {
  const _Square();

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    return SizedBox.square(
      dimension: icon.size,
      child: Center(
        child: Container(
          width: icon.size! * 16 / 24,
          height: icon.size! * 16 / 24,
          decoration: BoxDecoration(
            color: icon.color,
            borderRadius: BorderRadius.circular(icon.size! * 3 / 24),
          ),
        ),
      ),
    );
  }
}

const _me = SeatInfo(
  name: 'You',
  color: Color(0xFF2EC4B6),
  line: '12 pts',
  progress: .4,
  state: SeatState.active,
  me: true,
);
const _done = SeatInfo(
  name: 'Sara',
  color: Color(0xFFFF8FA3),
  line: '9 pts',
  state: SeatState.done,
);
const _third = SeatInfo(
  name: 'Omar',
  color: Color(0xFF8ECAE6),
  line: '3 left',
  progress: .25,
);

/// The frame's side padding around a row, as in `.gs.gf`.
Widget _row(double height, Widget child) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 12),
  child: SizedBox(width: 276, height: height, child: child),
);

/// Holds breathing glows still, as the web shots are taken.
Widget _still(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  ),
);

void _tap() {}

const _block = ColoredBox(color: Color(0x33000000));

/// The game frame with plain blocks for its chips and room rows.
Widget _game({SeatInfo second = _done}) => GameFrame(
  bar: const GameBar(
    title: 'Double Six',
    subtitle: 'Table 4 · 100 coins',
    leading: GameBarButton(label: 'Back', icon: _Square(), onPressed: _tap),
    trailing: GameBarButton(
      label: 'Settings',
      icon: _Square(),
      onPressed: _tap,
    ),
  ),
  chips: _block,
  players: PlayerStrip(seats: [_me, second]),
  room: _block,
  board: const BoardShell(myTurn: true, child: SizedBox.expand()),
  hud: const GameHud(
    center: RollButton(onPressed: _tap),
    right: GameBarButton(
      label: 'Scores',
      icon: _Square(),
      inHud: true,
      onPressed: _tap,
    ),
  ),
);

/// The whole pages in tools/tokens/extract_components.py.
final _pages = <String, Widget>{'page': const PageBackdrop(), 'game': _game()};

/// The frame samples in tools/tokens/extract_components.py, with their box.
final _samples = <String, (Widget, Size)>{
  'strip_duel': (
    _row(56, const PlayerStrip(seats: [_me, _done])),
    const Size(340, 120),
  ),
  'strip_three': (
    _row(56, const PlayerStrip(seats: [_me, _done, _third])),
    const Size(340, 120),
  ),
  'gbar': (
    const SizedBox(
      width: 300,
      child: GameBar(
        title: 'Double Six',
        subtitle: 'Table 4 · 100 coins',
        leading: GameBarButton(label: 'Back', icon: _Square(), onPressed: _tap),
        trailing: GameBarButton(
          label: 'Settings',
          icon: _Square(),
          onPressed: _tap,
        ),
      ),
    ),
    const Size(340, 120),
  ),
  'shell': (
    const SizedBox(
      width: 300,
      height: 120,
      child: BoardShell(child: SizedBox.expand()),
    ),
    const Size(340, 200),
  ),
  'shell_myturn': (
    const SizedBox(
      width: 300,
      height: 120,
      child: BoardShell(myTurn: true, child: SizedBox.expand()),
    ),
    const Size(340, 200),
  ),
  'roll': (const RollButton(onPressed: _tap), const Size(340, 130)),
  'roll_off': (const RollButton(onPressed: null), const Size(340, 130)),
};

const _sets = [
  (Board.classic, Brightness.light),
  (Board.arcade, Brightness.dark),
  (Board.ocean, Brightness.dark),
];

void main() {
  setUpAll(loadGameFonts);

  for (final MapEntry(key: name, value: widget) in _pages.entries) {
    for (final (board, mode) in _sets) {
      testWidgets('$name page on ${board.name} ${mode.name} matches the web', (
        tester,
      ) async {
        final diff = await diffAgainstWeb(
          tester,
          child: _still(widget),
          page: true,
          board: board,
          mode: mode,
          size: const Size(390, 780),
          reference:
              'test/fixtures/components/${name}__${board.name}_${mode.name}.png',
        );
        expect(diff.over, lessThan(.01), reason: '$diff');
        expect(diff.mean, lessThan(2), reason: '$diff');
      });
    }
  }

  for (final height in [600.0, 700.0, 780.0, 844.0]) {
    testWidgets('every row fits and the board keeps its size at $height', (
      tester,
    ) async {
      tester.view
        ..physicalSize = Size(360, height)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<Size> board(SeatInfo second) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: GameTheme.build(Board.classic, Brightness.light),
            home: Material(child: _still(_game(second: second))),
          ),
        );
        expect(tester.takeException(), isNull);
        return tester.getSize(find.byType(BoardShell));
      }

      expect(await board(_done), await board(_third));
    });
  }

  for (final MapEntry(key: name, value: (widget, size)) in _samples.entries) {
    for (final (board, mode) in _sets) {
      testWidgets('$name on ${board.name} ${mode.name} matches the web', (
        tester,
      ) async {
        final diff = await diffAgainstWeb(
          tester,
          child: _still(widget),
          board: board,
          mode: mode,
          size: size,
          viewHeight: 780,
          reference:
              'test/fixtures/components/${name}__${board.name}_${mode.name}.png',
        );
        expect(diff.over, lessThan(.025), reason: '$diff');
        expect(diff.mean, lessThan(4), reason: '$diff');
      });
    }
  }
}
