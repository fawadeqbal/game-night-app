import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/shell/start_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<void> pull(WidgetTester tester, double by) async {
    final finger = await tester.startGesture(const Offset(190, 320));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(Offset(0, by / 10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  for (final path in ['/', '/new', '/quick', '/quick/double_six']) {
    testWidgets('pulling $path down rolls the dice and asks again', (
      tester,
    ) async {
      final app = await pumpApp(tester, fakes);
      if (path != '/') await app.open(path);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RollingDice), findsNothing);

      await pull(tester, 300);
      expect(find.byType(RollingDice), findsOne);
      expect(fakes.refreshes, 1);

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RollingDice), findsNothing);
    });
  }

  testWidgets('a short pull asks for nothing', (tester) async {
    await pumpApp(tester, fakes);
    await pull(tester, 40);
    expect(fakes.refreshes, 0);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the app starts with the mark and the dice', (tester) async {
    await tester.pumpWidget(const StartScreen());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(BrandMark), findsOne);
    expect(find.byType(RollingDice), findsOne);
    expect(find.text('Loading…'), findsOne);
  });
}
