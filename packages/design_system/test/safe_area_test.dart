import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

void _tap() {}

const _icon = Icon(Icons.close);

/// An iPhone with a Dynamic Island, upright and on its side.
const _phones = {
  'upright': (Size(390, 844), EdgeInsets.fromLTRB(0, 59, 0, 34)),
  'on its side': (Size(844, 390), EdgeInsets.fromLTRB(59, 0, 59, 21)),
};

Future<void> _show(
  WidgetTester tester,
  (Size, EdgeInsets) phone,
  Widget child,
) async {
  final (size, insets) = phone;
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: GameTheme.build(Board.classic, Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: insets,
          viewPadding: insets,
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: Material(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadGameFonts);

  for (final MapEntry(key: name, value: phone) in _phones.entries) {
    final (size, insets) = phone;
    final safe = insets.deflateRect(Offset.zero & size);

    void expectSafe(WidgetTester tester, Finder finder) {
      expect(finder, findsWidgets);
      for (var i = 0; i < finder.evaluate().length; i++) {
        final rect = tester.getRect(finder.at(i));
        expect(
          safe.expandToInclude(rect),
          safe,
          reason: '${finder.at(i)} at $rect leaves the safe area $safe',
        );
      }
    }

    testWidgets('the game frame keeps clear of the notch, $name', (
      tester,
    ) async {
      await _show(
        tester,
        phone,
        const GameFrame(
          bar: GameBar(
            title: 'Double Six',
            leading: GameBarButton(label: 'Back', icon: _icon, onPressed: _tap),
          ),
          board: BoardShell(child: SizedBox.expand()),
          hud: GameHud(
            center: RollButton(onPressed: _tap),
            right: GameBarButton(
              label: 'Scores',
              icon: _icon,
              inHud: true,
              onPressed: _tap,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      for (final finder in [
        find.byType(Text),
        find.byType(BoardShell),
        find.byType(RollButton),
        find.byIcon(Icons.close),
      ]) {
        expectSafe(tester, finder);
      }
      // The background still fills the screen.
      expect(tester.getSize(find.byType(PageBackdrop)), size);
    });

    testWidgets('the top bar keeps clear of the notch, $name', (tester) async {
      await _show(
        tester,
        phone,
        const Align(
          alignment: Alignment.topCenter,
          child: TopBar(
            title: 'Game Night',
            actions: [FeltButton(label: 'Settings', onPressed: _tap)],
          ),
        ),
      );
      expectSafe(tester, find.byType(Text));
      expectSafe(tester, find.byType(FeltButton));
    });

    testWidgets('a sheet keeps clear of the home bar, $name', (tester) async {
      await _show(
        tester,
        phone,
        Builder(
          builder: (context) => GameButton(
            label: 'Open',
            onPressed: () => showGameSheet<void>(
              context,
              builder: (_) =>
                  const GameSheet(title: 'Rules', child: Text('Roll a six.')),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expectSafe(tester, find.byType(GameSheet));
    });
  }
}
