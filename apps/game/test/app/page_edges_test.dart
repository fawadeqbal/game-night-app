import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app.dart';
import 'package:game_night/app/looks.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('what is around the app follows the board and the mode', (
    tester,
  ) async {
    final fakes = FakeServices(account: ali);
    await pumpApp(tester, fakes);
    Color felt(Board board, Brightness mode) =>
        GameColors.resolve(board, mode).felt;
    expect(fakes.edges, [felt(Board.midnight, Brightness.light)]);

    final ref = ProviderScope.containerOf(
      tester.element(find.byType(GameNightApp)),
    );
    ref.read(modeProvider.notifier).choose(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(fakes.edges.last, felt(Board.midnight, Brightness.dark));

    ref.read(settingsProvider.notifier).set('board', 'onyx');
    await tester.pumpAndSettle();
    expect(fakes.edges.last, felt(Board.onyx, Brightness.dark));
    expect(fakes.edges, hasLength(3));
  });
}
