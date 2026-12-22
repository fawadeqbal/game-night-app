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
  final mine = sampleProgress(
    coins: 700,
    gems: 45,
  ).copyWith(items: const {'box_lucky': 2, 'boost': 3});

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = mine;
    fakes.store
      ..keptPrices.value = samplePrices
      ..keptStore.value = sampleStore
      ..keptOdds.value = sampleOdds
      ..after = mine;
  });

  Future<TestApp> start(WidgetTester tester, [String page = '/store']) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(page);
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> press(WidgetTester tester, Finder what) async {
    await Scrollable.ensureVisible(tester.element(what), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pump();
  }

  Finder on(Finder card, String label) =>
      find.descendant(of: card, matching: find.text(label));

  Finder offer(String name) => find.widgetWithText(OfferRow, name);
  Finder box(String name) => find.widgetWithText(BoxTile, name);
  Finder tile(String name) => find.widgetWithText(LookTile, name);

  Future<void> buy(WidgetTester tester, Finder price) async {
    await press(tester, price);
    expect(fakes.store.done, isEmpty);
    await tester.tap(find.text('Tap to buy'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  group('shop', () {
    testWidgets('a pile of coins for gems, and what it brought', (
      tester,
    ) async {
      await start(tester);
      await buy(tester, on(tile('Pile of coins'), '10'));
      expect(fakes.store.done, ['offer coins_s']);
      final pop = tester.widget<RewardPop>(find.byType(RewardPop));
      expect(pop.title, 'Pile of coins');
      expect(find.bySemanticsLabel(RegExp('300 coins')), findsWidgets);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(RewardPop), findsNothing);
    });

    testWidgets('a bundle, a box and an item', (tester) async {
      await start(tester);
      for (final (price, done) in [
        (on(offer('Starter pack'), '20'), 'offer starter'),
        (on(box('Golden box'), '40'), 'offer box_g1'),
        (on(offer('Coin boost'), '150'), 'offer boost_1'),
      ]) {
        fakes.store.done.clear();
        await buy(tester, price);
        expect(fakes.store.done, [done]);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
      expect(on(offer('Coin boost'), '×3'), findsOne);
    });

    testWidgets('what is sold out or costs too much', (tester) async {
      await start(tester);
      expect(on(tile('Crate of gems'), 'Tomorrow'), findsOne);
      await press(tester, on(box('Diamond box'), '100'));
      expect(find.text('Tap to buy'), findsNothing);
    });

    testWidgets("a deal, and one that is the player's", (tester) async {
      await start(tester);
      expect(on(tile('Sunset'), 'Yours'), findsOne);
      expect(find.text('−30%'), findsNWidgets(2));
      expect(find.text('Ends in 9h 59m'), findsOne);
      await buy(tester, on(tile('Marble'), '140'));
      expect(fakes.store.done, ['deal dice marble']);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('the gift, and when the next one comes', (tester) async {
      await start(tester);
      await press(tester, on(offer('Free gift'), 'Claim'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(fakes.store.done, ['gift']);
      fakes.store.keptStore.value = sampleStore.copyWith(
        giftReadyAt: DateTime(2026, 12, 22, 15, 30),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Next gift in 3h 30m'), findsOne);
      expect(find.text('Claim'), findsNothing);
    });

    testWidgets('a link opens it at a part, and so does a tap', (tester) async {
      await start(tester, '/store/bundles');
      final bundle = find.text('Starter pack').hitTestable();
      expect(bundle, findsOne);
      Scrollable.of(tester.element(find.text('Starter pack'))).position
          .jumpTo(0);
      await tester.pumpAndSettle();
      expect(bundle, findsNothing);
      await tester.tap(find.bySemanticsLabel('Coins').first);
      await tester.pumpAndSettle();
      expect(find.text('Pile of coins').hitTestable(), findsOne);
    });

    testWidgets('new things keep the names the team gave them', (tester) async {
      fakes.store.keptStore.value = sampleStore.copyWith(
        offers: [
          sampleStore.offers.last.copyWith(title: 'Eid boost', tag: 'Eid'),
        ],
      );
      await start(tester);
      expect(offer('Eid boost'), findsOne);
      expect(find.text('Eid'), findsOne);
      expect(find.text('Bundles'), findsNothing);
    });
  });

  group('boxes', () {
    Future<void> open(WidgetTester tester) async {
      await press(tester, on(box('Lucky box'), 'Open'));
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('every prize with its chance', (tester) async {
      await start(tester, '/inventory');
      await press(tester, on(box('Lucky box'), "What's inside"));
      await tester.pumpAndSettle();
      expect(find.byType(OddsRow), findsNWidgets(3));
      expect(find.text('27.5%'), findsOne);
      expect(find.text('40%'), findsOne);
    });

    testWidgets('a new look can be put on at once', (tester) async {
      fakes.store.box = OpenedBox(
        reward: const Reward(look: LookId('dice', 'gold')),
        progress: mine,
      );
      await start(tester, '/inventory');
      await open(tester);
      expect(find.text('Opening your Lucky box…'), findsOne);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Dice: Gold'), findsOne);
      await tester.tap(find.text('Use it now'));
      await tester.pumpAndSettle();
      expect(fakes.store.done, ['open lucky', 'wear dice gold']);
    });

    testWidgets('coins instead, and then another one', (tester) async {
      fakes.store.box = OpenedBox(
        reward: const Reward(money: Money(coins: 200)),
        progress: mine,
        note: 'You own every look, so you get coins',
      );
      await start(tester, '/inventory');
      await open(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('You own every look, so you get coins'), findsOne);
      expect(find.text('Use it now'), findsNothing);
      await tester.tap(find.text('Open another (2 left)'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(fakes.store.done, ['open lucky', 'open lucky']);
    });

    testWidgets('why it did not open', (tester) async {
      fakes.store.failure = const NetworkFailure();
      await start(tester, '/inventory');
      await open(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Notice), findsOne);
      expect(find.text('Use it now'), findsNothing);
    });

    testWidgets('no boxes leads to them', (tester) async {
      fakes.progress.kept.value = sampleProgress();
      final app = await start(tester, '/inventory');
      await press(tester, find.text('No boxes yet'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/store/boxes');
    });
  });

  for (final (language, scale) in [('en', 2.0), ('ur', 1.0)]) {
    testWidgets('fits a small phone, $language at $scale', (tester) async {
      Look.small.wear(tester, fakes);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await pumpApp(tester, fakes, locale: Locale(language));
      for (final page in ['/store', '/inventory']) {
        await app.open(page);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
