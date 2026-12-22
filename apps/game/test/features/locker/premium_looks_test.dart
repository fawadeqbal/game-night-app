import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/drawing_work.dart';
import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';
import '../../support/store_samples.dart';

const _premium = ['onyx', 'mughal', 'truck'];
const _kinds = [LookKind.dice, LookKind.theme, LookKind.frame];

/// The looks that are pictures, in the games and in the shop.
void main() {
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.carrom.load();
    await loadAllLookArt();
  });

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  void wear(WidgetTester tester, String id, {Look phone = Look.base}) {
    fakes.progress.kept.value = sampleProgress(coins: 3480000, gems: 36)
        .copyWith(
          equipped: {for (final kind in _kinds) kind.name: id},
          owned: {for (final kind in _kinds) '${kind.name}:$id'},
        );
    phone.wear(tester, fakes);
  }

  Future<void> play(WidgetTester tester, GameRules rules) async {
    final room = RoomSnapshot(
      room: sampleRoom(
        name: 'Friday night',
        status: RoomStatus.playing,
        rules: rules,
      ).copyWith(round: 1, turnSeat: 0),
      players: const [aliInRoom, saraInRoom],
    );
    fakes.rooms.current = rules is CarromRules
        ? const CarromEngine().write(const CarromEngine().start(rules, 2), room)
        : room;
    final app = await pumpApp(tester, fakes);
    app.navigation.open('/room/abc234');
    await tester.pump(const Duration(milliseconds: 100));
    for (var at = 0; at < 60; at++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> sees(WidgetTester tester, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );

  for (final id in _premium) {
    testWidgets('$id at double six', (tester) async {
      wear(tester, id);
      await play(tester, const GameRules.doubleSix());
      fakes.moves.dice.add([6, 6]);
      await tester.tap(find.byType(RollButton));
      for (var at = 0; at < 100; at++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await sees(tester, '${id}_double_six');
    });

    testWidgets('$id at carrom', (tester) async {
      wear(tester, id);
      await play(tester, const CarromRules());
      await sees(tester, '${id}_carrom');
    });

    testWidgets('$id on a small phone, dark', (tester) async {
      wear(tester, id, phone: Look.small);
      fakes.settings.values['mode'] = 'dark';
      await play(tester, const GameRules.doubleSix());
      expect(tester.takeException(), isNull);
      await sees(tester, '${id}_small_dark');
    });
  }

  group('in the shop', () {
    setUp(() => fakes.store.keptStore.value = sampleStore);

    const coins = {
      LookKind.dice: 2000000,
      LookKind.theme: 5000000,
      LookKind.frame: 1000000,
    };

    Finder names() => find.widgetWithText(LookTile, 'Mughal Garden');

    testWidgets('not before the server sells it', (tester) async {
      fakes.store.keptPrices.value = samplePrices;
      wear(tester, 'onyx');
      final app = await pumpApp(tester, fakes);
      await app.open('/shop/frame');
      expect(find.text('Royal Onyx'), findsWidgets);
      expect(names(), findsNothing);
    });

    testWidgets('and then like any other', (tester) async {
      fakes.store.keptPrices.value = samplePrices.copyWith(
        looks: {
          for (final kind in _kinds)
            for (final id in _premium)
              kind.look(id): LookPrice(retired: false, coins: coins[kind]),
        },
      );
      for (final kind in _kinds) {
        wear(tester, 'truck');
        final app = await pumpApp(tester, fakes);
        await app.open('/shop/${kind.name}');
        await Scrollable.ensureVisible(tester.element(names()), alignment: .5);
        await tester.pumpAndSettle();
        await sees(tester, 'shop_${kind.name}');
        drawingWork(tester);
        final work = drawingWork(tester);
        expect(work.layers, lessThanOrEqualTo(6));
        expect(work.blurs, lessThanOrEqualTo(42));
      }
    });
  });
}
