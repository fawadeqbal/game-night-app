import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/local/local_session.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/results/game_hero.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/saved_games.dart';

/// A phone in airplane mode plays every game to its end.
void main() {
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.tiles.load();
    await BoardGrain.carrom.load();
  });

  FakeServices offline() =>
      FakeServices(account: ali)..connectivity.online.value = false;

  for (final mode in LocalMode.values) {
    for (final game in GameKind.values) {
      testWidgets('${game.id}, ${mode.name}', (tester) async {
        final path = mode == LocalMode.computer ? '/cpu' : '/offline';
        final chance = Random(5);
        var fakes = offline();
        fakes.settings.values['training_offered_ali'] = 'yes';
        Look.base.wear(tester, fakes);
        var app = await pumpApp(tester, fakes, chance: chance);
        await app.open('$path/${game.id}');
        await tester.tap(find.byType(DockButton).last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        ProviderContainer container() =>
            ProviderScope.containerOf(tester.element(find.byType(GameFrame)));
        final engine = playGames[game]!.engine;
        int moves() => container().read(localPlayProvider).last?.id ?? 0;

        Future<void> playOn(bool Function() isEnough) async {
          for (var tries = 0; !isEnough(); tries++) {
            expect(tries, lessThan(6000), reason: 'It never ends');
            final view = container().read(localPlayProvider);
            final player = view.snapshot.turnPlayer;
            if (player != null &&
                view.canPlay(player.userId) &&
                !LocalTable.isBot(player.userId)) {
              container()
                  .read(localPlayProvider.notifier)
                  .play(
                    playGames[game]!.isThrow(view.snapshot)
                        ? null
                        : engine.choose(engine.read(view.snapshot), chance),
                  );
            }
            await tester.pump(const Duration(milliseconds: 500));
          }
        }

        bool isOver() => find.byType(GameHero).evaluate().isNotEmpty;

        // Half of it, and then the app is closed.
        await playOn(() => moves() >= 3);
        final before = moves();
        await tester.pumpWidget(const SizedBox());
        fakes = offline()..settings.values.addAll(fakes.settings.values);
        app = await pumpApp(tester, fakes, chance: chance);
        await app.open(path);
        await tester.tap(find.text('Carry on'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(moves(), before);

        await playOn(isOver);
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('REMATCH'), findsOne);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('and has the rules, and replays kept on the phone', (
    tester,
  ) async {
    final fakes = offline()..history.record = webGame(GameKind.snakes);
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open('/rules');
    expect(find.byType(RuleStep), findsWidgets);
    app.navigation.open('/replay/a-game');
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(SnakesBoardView), findsOne);
    await tester.pumpWidget(const SizedBox());
  });
}
