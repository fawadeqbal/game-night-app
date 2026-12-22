import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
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
    equipped: const {'dice': 'ocean'},
    owned: const {'dice:classic', 'dice:ocean'},
    items: const {'boost': 2, 'freeze': 1},
  );

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = mine;
    fakes.progress.walletKept.value = sampleWallet;
    fakes.store
      ..keptPrices.value = samplePrices
      ..after = mine;
  });

  Future<TestApp> start(WidgetTester tester, String page) async {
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

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  group('wallet', () {
    testWidgets('what there is, and where it came from', (tester) async {
      await start(tester, '/wallet');
      final cards = tester.widgetList<BalanceCard>(find.byType(BalanceCard));
      expect([for (final card in cards) card.amount], ['460', '45']);
      expect(
        [
          for (final row in tester.widgetList<WalletRow>(
            find.byType(WalletRow),
          ))
            (row.title, row.coins, row.gems),
        ],
        [
          ('Won the pot · ABC234', 45, 0),
          ('Table stake · ABC234', -20, 0),
          ('Bought Ruby', -150, 0),
          ('Challenge: Win 2 games', 30, 2),
          ('Gems to coins', 300, -10),
          ('Reached level 4', 0, 5),
          ('Season reward · November 2026 · Gold', 200, 30),
          ('Sorry for the wait', 100, 0),
          ('Adjustment', 20, 0),
        ],
      );
      expect(find.text('Yesterday'), findsOne);
    });

    testWidgets('gems for coins takes two taps', (tester) async {
      await start(tester, '/wallet');
      await press(tester, find.text('Swap 10 gems for 300 coins'));
      expect(fakes.store.done, isEmpty);
      await tester.tap(find.text('Tap again to swap 10 gems'));
      await settle(tester);
      expect(fakes.store.done, ['swap 1']);
    });

    testWidgets('a free top-up when there is one', (tester) async {
      fakes.progress.kept.value = sampleProgress().copyWith(canTopUp: true);
      await start(tester, '/wallet');
      await press(tester, find.text('Free top-up to 200 coins'));
      await settle(tester);
      expect(fakes.progress.done, ['top up']);
      // Too few gems to swap.
      await press(tester, find.text('Swap 10 gems for 300 coins'));
      expect(find.text('Tap again to swap 10 gems'), findsNothing);
    });

    testWidgets('no top-up with coins left', (tester) async {
      await start(tester, '/wallet');
      expect(find.text('Free top-up to 200 coins'), findsNothing);
    });

    testWidgets('older lines come with a tap', (tester) async {
      fakes.progress.walletKept.value = [
        for (var i = 40; i > 0; i--) sampleWallet.first.copyWith(id: i),
      ];
      await start(tester, '/wallet');
      expect(find.byType(WalletRow), findsNWidgets(30));
      await press(tester, find.text('Show older'));
      await tester.pumpAndSettle();
      expect(find.byType(WalletRow), findsNWidgets(40));
      expect(find.text('Show older'), findsNothing);
    });

    testWidgets('how to get more, with what the server pays', (tester) async {
      fakes.progress.walletKept.value = const [];
      await start(tester, '/wallet');
      expect(find.textContaining('Nothing yet.'), findsOne);
      await press(tester, find.text('How to earn coins and gems'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('5 coins for each game with friends, 10 more'),
        findsOne,
      );
    });
  });

  group('inventory', () {
    testWidgets('only what you own', (tester) async {
      await start(tester, '/inventory');
      expect(
        [
          for (final tile in tester.widgetList<LookTile>(find.byType(LookTile)))
            (tile.name, tile.isInUse),
        ],
        [
          ('Coin boost', false),
          ('Streak freeze', false),
          ('Classic', false),
          ('Ocean', true),
        ],
      );
      expect(find.text('2 of 12'), findsOne);
    });

    testWidgets('starting a boost', (tester) async {
      await start(tester, '/inventory');
      await press(
        tester,
        find.descendant(
          of: find.widgetWithText(LookTile, 'Coin boost'),
          matching: find.text('Use'),
        ),
      );
      await settle(tester);
      expect(fakes.store.done, ['use boost']);
      fakes.progress.kept.value = mine.copyWith(boostGames: 3);
      await tester.pumpAndSettle();
      expect(
        find.text('Your next 3 games with friends pay double coins'),
        findsOne,
      );
    });

    testWidgets('more of a kind is in the locker', (tester) async {
      final app = await start(tester, '/inventory');
      await press(tester, find.bySemanticsLabel('More Boards'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/shop/theme');
    });

    testWidgets('no items leads to them', (tester) async {
      fakes.progress.kept.value = sampleProgress();
      final app = await start(tester, '/inventory');
      await press(tester, find.text('No items yet'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/shop/items');
    });
  });

  for (final (language, scale) in [('en', 2.0), ('ur', 1.0)]) {
    testWidgets('both fit a small phone, $language at $scale', (tester) async {
      Look.small.wear(tester, fakes);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await pumpApp(tester, fakes, locale: Locale(language));
      for (final page in ['/wallet', '/inventory']) {
        await app.open(page);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
