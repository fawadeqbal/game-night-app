import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {bool reduced = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: MaterialApp(
    theme: GameTheme.build(Board.classic, Brightness.light),
    home: Scaffold(
      body: Center(child: SizedBox(width: 300, child: child)),
    ),
  ),
);

void main() {
  testWidgets('a button calls back on tap and is a labelled button', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(GameButton(label: 'Play now', onPressed: () => taps++)),
    );
    await tester.tap(find.byType(GameButton));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(GameButton)),
      matchesSemantics(
        label: 'Play now',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('a disabled button ignores taps and looks faded', (tester) async {
    await tester.pumpWidget(
      _app(const GameButton(label: 'Go', onPressed: null)),
    );
    await tester.tap(find.byType(GameButton), warnIfMissed: false);
    expect(
      tester.widget<ColorFiltered>(find.byType(ColorFiltered)).colorFilter,
      ColorFilter.matrix(
        DisabledLook.saturate(
          DisabledLook.saturation,
          opacity: DisabledLook.opacity,
        ),
      ),
    );
  });

  testWidgets('big buttons sink 4 px while pressed, not with reduced motion', (
    tester,
  ) async {
    Future<double> sink({required bool reduced}) async {
      await tester.pumpWidget(
        _app(
          BigButton(
            kind: BigButtonKind.quick,
            title: 'Quick',
            onPressed: () {},
          ),
          reduced: reduced,
        ),
      );
      final top = tester.getTopLeft(find.byType(DecoratedBox).first).dy;
      final g = await tester.startGesture(
        tester.getCenter(find.byType(BigButton)),
      );
      await tester.pumpAndSettle();
      final pressed = tester.getTopLeft(find.byType(DecoratedBox).first).dy;
      await g.up();
      await tester.pumpAndSettle();
      return pressed - top;
    }

    expect(await sink(reduced: false), BigButton.pressDepth);
    expect(await sink(reduced: true), 0);
  });

  test('home button hues are mixed with the board', () {
    final classic = BigButtonLook.of(
      BigButtonKind.quick,
      GameColors.resolve(Board.classic, Brightness.light),
    );
    final ocean = BigButtonLook.of(
      BigButtonKind.quick,
      GameColors.resolve(Board.ocean, Brightness.light),
    );
    expect(classic.bottom, isNot(ocean.bottom));
  });
}
