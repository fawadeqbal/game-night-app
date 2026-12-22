import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';
import '../../support/store_samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  final mine = sampleProgress(coins: 460, gems: 45).copyWith(
    equipped: const {'dice': 'classic', 'title': 'rookie', 'frame': 'gold'},
    owned: const {'dice:ocean', 'frame:gold'},
    items: const {'boost': 2},
  );

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = mine;
    fakes.store
      ..keptPrices.value = samplePrices
      ..after = mine;
  });

  Future<TestApp> start(WidgetTester tester, [String page = '/shop']) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(page);
    await tester.pumpAndSettle();
    return app;
  }

  Finder tile(String name) => find.widgetWithText(LookTile, name);

  Future<void> press(WidgetTester tester, Finder what) async {
    await Scrollable.ensureVisible(tester.element(what), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pump();
  }

  Future<void> buy(WidgetTester tester) async {
    await tester.tap(find.text('Tap to buy'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// The button on a tile, by what it says.
  Finder button(String name, String label) =>
      find.descendant(of: tile(name), matching: find.text(label));

  testWidgets('how things stand with each look', (tester) async {
    await start(tester);
    expect(tester.widget<LookTile>(tile('Classic')).isInUse, isTrue);
    expect(button('Classic', 'In use'), findsOne);
    expect(button('Ocean', 'Use'), findsOne);
    expect(button('Ruby', '150'), findsOne);
    expect(button('Ruby', 'Free at level 3'), findsOne);
    // For either, and for more than there is.
    expect(button('Gold', '800'), findsOne);
    expect(button('Gold', '40'), findsOne);
    // No longer sold.
    expect(tile('Lava'), findsNothing);
  });

  testWidgets('using what you have', (tester) async {
    await start(tester);
    await press(tester, button('Ocean', 'Use'));
    expect(fakes.store.done, ['wear dice ocean']);
  });

  testWidgets('the second tap buys it and puts it on', (tester) async {
    await start(tester);
    await press(tester, button('Ruby', '150'));
    expect(fakes.store.done, isEmpty);
    await buy(tester);
    expect(fakes.store.done, ['look dice ruby coins', 'wear dice ruby']);
  });

  testWidgets('with gems, when it goes wrong', (tester) async {
    await start(tester);
    fakes.store.failure = const NetworkFailure();
    await press(tester, button('Gold', '40'));
    await tester.tap(find.text('Tap to buy'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(fakes.store.done, ['look dice gold gems']);
    expect(find.byType(ToastCard), findsOne);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('what costs more than you have can not be bought', (
    tester,
  ) async {
    await start(tester);
    await press(tester, button('Gold', '800'));
    expect(find.text('Tap to buy'), findsNothing);
  });

  testWidgets('trying dice on', (tester) async {
    await start(tester);
    await press(tester, find.bySemanticsLabel('Try Ruby'));
    await tester.pumpAndSettle();
    final stage = find.byType(DiceStage);
    expect(tester.widget<DiceStage>(stage).skin, DiceSkin.ruby);
    await tester.tap(stage);
    await tester.pump();
    expect(tester.widget<DiceStage>(stage).throwId, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('every kind opens by its address', (tester) async {
    final app = await start(tester, '/shop/title');
    expect(button('Winner', 'Win 10 games'), findsOne);
    for (final (kind, name) in [
      ('theme', 'Green felt'),
      ('frame', 'Silver'),
      ('sound', 'Settings pack'),
      ('stickers', 'Party pack'),
    ]) {
      await app.open('/shop/$kind');
      await tester.pump(const Duration(seconds: 1));
      expect(tile(name), findsOne);
    }
  });

  testWidgets('each kind can be tried on', (tester) async {
    final app = await start(tester);
    for (final kind in LookKind.values) {
      await app.open('/shop/${kind.name}');
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.bySemanticsLabel(RegExp('^Try ')).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(GameSheet), findsOne);
      Navigator.of(tester.element(find.byType(GameSheet))).pop();
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('a sticker pack is bought, not worn', (tester) async {
    await start(tester, '/shop/stickers');
    await press(tester, button('Party pack', '250'));
    await buy(tester);
    expect(fakes.store.done, ['look stickers party coins']);
  });

  testWidgets('items, with how many you have', (tester) async {
    await start(tester, '/shop/items');
    expect(button('Coin boost', '×2'), findsOne);
    await press(tester, button('Coin boost', '120'));
    await buy(tester);
    expect(fakes.store.done, ['item boost coins']);
  });

  testWidgets('the balance opens the wallet', (tester) async {
    final app = await start(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('Wallet.*460.*45')));
    await tester.pumpAndSettle();
    expect(app.path.last, '/wallet');
  });

  for (final (look, language, scale) in [
    (Look.small, 'en', 2.0),
    (Look.small, 'ur', 1.0),
  ]) {
    testWidgets('fits a small phone, $language at $scale', (tester) async {
      look.wear(tester, fakes);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await pumpApp(tester, fakes, locale: Locale(language));
      for (final page in [...LookKind.values.map((k) => k.name), 'items']) {
        await app.open('/shop/$page');
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      }
    });
  }
}
