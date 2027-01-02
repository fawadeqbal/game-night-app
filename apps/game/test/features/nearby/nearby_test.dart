import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_session.dart';
import 'package:game_night/features/results/game_hero.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:gn_voice/gn_voice.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/fake_voice.dart';
import '../../support/looks.dart';
import '../../support/nearby_phones.dart';
import '../../support/pump_app.dart';

/// The player's phone is in airplane mode the whole time.
void main() {
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.tiles.load();
    await BoardGrain.carrom.load();
  });

  late FakeServices fakes;
  late NearbyFriends friends;

  Future<TestApp> start(WidgetTester tester) async {
    fakes = FakeServices(account: ali)..connectivity.online.value = false;
    Look.base.wear(tester, fakes);
    friends = NearbyFriends(tester, fakes.nearby);
    return pumpApp(tester, fakes);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 600));
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(GamePage).first));

  /// The player and [friend] take turns until there is a result.
  Future<void> playToTheEnd(
    WidgetTester tester,
    String code,
    NearbySeat friend, {
    void Function(int turn)? onTurn,
  }) async {
    await skipSteps(tester);
    final chance = Random(5);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameFrame)),
    );
    bool isOver() => find.byType(GameHero).evaluate().isNotEmpty;
    for (var tries = 0; !isOver(); tries++) {
      expect(tries, lessThan(4000), reason: 'It never ends');
      onTurn?.call(tries);
      final view = container.read(playProvider(code));
      if (view != null && view.canPlay(ali.id)) {
        final game = playGames[view.room.game]!;
        final move = game.isThrow(view.snapshot)
            ? null
            : game.engine.choose(game.engine.read(view.snapshot), chance);
        await tester.runAsync(() async {});
        final _ = container.read(playProvider(code).notifier).play(move);
      }
      await tester.pump(const Duration(milliseconds: 400));
      if (friend.snapshot?.room.status == RoomStatus.playing) {
        await friends.play(friend, chance);
      }
    }
    await tester.pump(const Duration(seconds: 2));
  }

  for (final isOnNetwork in [true, false]) {
    testWidgets('talks ${isOnNetwork ? 'on one Wi-Fi' : 'not by Bluetooth'}', (
      tester,
    ) async {
      final app = await start(tester);
      fakes.nearby.isOnNetwork = isOnNetwork;
      app.navigation.open('/nearby');
      await settle(tester);
      await tester.tap(find.byType(DockButton));
      await settle(tester);
      await tester.tap(find.byType(DockButton).last);
      await settle(tester);
      final code = tester.widget<BigCode>(find.byType(BigCode)).code;
      final sara = await friends.join('Sara', code);
      await settle(tester);

      final phone = FakeVoicePhone();
      final call = VoiceCall(
        me: sara.userId,
        name: 'Sara',
        phone: phone,
        send: (message) => sara.send(RoomSignal.voice(message)),
        servers: () async => const [],
      );
      final signals = sara.updates.listen((update) {
        if (update case RoomSignalled(signal: VoiceSignal(:final data))) {
          call.receive(data);
        }
      });
      if (isOnNetwork) await call.join();
      await settle(tester);
      await tester.tap(find.bySemanticsLabel(RegExp('^Join voice chat')));
      await settle(tester);
      if (isOnNetwork) {
        expect(call.state.people.single.name, 'Ali');
        final faces = tester.widget<VoiceFaces>(find.byType(VoiceFaces));
        expect(faces.faces, hasLength(2));
      } else {
        expect(find.textContaining('join the same Wi-Fi'), findsOne);
        expect(fakes.voice.isInCall, isFalse);
      }
      call.leave();
      final _ = signals.cancel();
      await friends.goHome();
    });
  }

  for (final game in GameKind.values.where((game) => game.isNearby)) {
    testWidgets('opens a table and plays ${game.id} to its end', (
      tester,
    ) async {
      final app = await start(tester);
      app.navigation.open('/nearby');
      await settle(tester);
      expect(find.textContaining('No table yet.'), findsOne);
      await tester.tap(find.byType(DockButton));
      await settle(tester);
      containerOf(tester);
      // The deck starts at the game played last.
      final names = {
        GameKind.doubleSix: 0,
        GameKind.snakes: 1,
        GameKind.carrom: 2,
        GameKind.kat: 3,
        GameKind.ticTacToe: 4,
        GameKind.archery: 5,
      };
      for (var at = 0; at < names[game]!; at++) {
        await tester.fling(find.byType(CardDeck), const Offset(-300, 0), 800);
        await settle(tester);
      }
      await tester.tap(find.byType(DockButton).last);
      await settle(tester);

      final code = tester.widget<BigCode>(find.byType(BigCode)).code;
      expect(code, hasLength(4));
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.text('Who can join?'), findsNothing);
      expect(find.textContaining('just you'), findsNothing);
      expect(find.textContaining('offline'), findsNothing);
      expect(fakes.nearby.tables.single.game, game);

      final sara = await friends.join('Sara', code);
      await settle(tester);
      expect(find.text('Sara'), findsOne);
      await tester.tap(find.byType(GameButton).last);
      await settle(tester);
      await playToTheEnd(tester, code, sara);
      expect(find.text('REMATCH'), findsOne);
      expect(find.text('Offline'), findsNothing);

      // Again, from both phones.
      await tester.tap(find.byType(DockButton));
      await settle(tester);
      await friends.ask(sara, NearbyAsk.rematch);
      await settle(tester);
      await skipSteps(tester);
      expect(find.byType(GameFrame), findsOne);
      expect(sara.snapshot!.room.round, 2);
      expect(tester.takeException(), isNull);
      await friends.goHome();
    });
  }

  testWidgets('sits down at the table whose QR code it reads', (tester) async {
    final app = await start(tester);
    final sara = await friends.open('Sara', rules: const KatRules());
    app.navigation.open('/nearby');
    await settle(tester);
    Future<void> scan(Result<String?> sees) async {
      fakes.scanner.sees = sees;
      await tester.tap(find.text('Scan a QR code').last);
      for (var i = 0; i < 4; i++) {
        await settle(tester);
      }
    }

    await scan(const Ok(null));
    expect(find.byType(ToastCard), findsNothing);
    await scan(const Ok('https://example.com/join/ABC123'));
    expect(find.textContaining('not from Game Night'), findsOne);
    await scan(const Err(UnexpectedFailure('no camera')));
    expect(find.textContaining('The camera did not open'), findsOne);

    await scan(Ok(InviteLink.nearby('table-sara', 'WRNG')));
    expect(find.textContaining("That's not the code"), findsOne);
    expect(find.text("Sara's table"), findsWidgets);
    await scan(Ok(InviteLink.nearby('table-sara', 'K7QX')));
    expect(app.navigation.path.last, '/room/K7QX');
    expect(sara.snapshot!.players.last.name, 'Ali');

    // And shows it to the next one.
    await tester.tap(find.text('Show a QR code'));
    await settle(tester);
    expect(
      tester.widget<QrSquare>(find.byType(QrSquare)).link,
      InviteLink.nearby('table-sara', 'K7QX'),
    );
    await friends.goHome();
  });

  testWidgets('sits down at the table of a friend with its code', (
    tester,
  ) async {
    final app = await start(tester);
    app.navigation.open('/nearby');
    await settle(tester);
    final sara = await friends.open('Sara', rules: const KatRules());
    await settle(tester);
    expect(find.text("Sara's table"), findsOne);
    await tester.tap(find.text('Join'));
    await settle(tester);

    await tester.enterText(find.byType(EditableText), 'aaaa');
    await settle(tester);
    expect(find.textContaining("That's not the code"), findsOne);
    await tester.enterText(find.byType(EditableText), 'k7qx');
    await settle(tester);
    await settle(tester);
    expect(find.byType(BigCode), findsOne);
    expect(sara.snapshot!.players.last.name, 'Ali');

    await friends.ask(sara, NearbyAsk.start);
    await settle(tester);
    await skipSteps(tester);
    expect(find.byType(GameFrame), findsOne);

    // Sara's phone is too far away for a moment.
    fakes.nearby
      ..isDead = true
      ..breakLines();
    await settle(tester);
    expect(find.text('Lost the table. Looking for it…'), findsOne);
    fakes.nearby.isDead = false;
    final isBack = find.text('Back at the table');
    for (var i = 0; i < 40 && isBack.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(isBack, findsOne);
    await playToTheEnd(tester, 'K7QX', sara);

    await friends.ask(sara, NearbyAsk.close);
    await settle(tester);
    expect(find.text('The table is closed'), findsOne);
    expect(fakes.settings.values['nearby_table'], isNull);
    await friends.goHome();
  });

  testWidgets('goes back to a table after the app was closed', (tester) async {
    var app = await start(tester);
    app.navigation.open('/nearby/open');
    await settle(tester);
    await tester.tap(find.byType(DockButton));
    await settle(tester);
    final code = tester.widget<BigCode>(find.byType(BigCode)).code;
    final sara = await friends.join('Sara', code);
    await settle(tester);
    await tester.tap(find.byType(GameButton).last);
    await settle(tester);
    await skipSteps(tester);
    final before = sara.snapshot!.room.round;
    final kept = fakes.settings.values['nearby_table'];
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameFrame)),
    );
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await settle(tester);
    expect(fakes.nearby.tables, isEmpty);

    final air = fakes.nearby;
    fakes = FakeServices(account: ali)
      ..nearby = air
      ..connectivity.online.value = false
      ..settings.values['nearby_table'] = kept!;
    app = await pumpApp(tester, fakes);
    app.navigation.open('/nearby');
    await settle(tester);
    expect(find.text('Your table is waiting'), findsOne);
    await tester.tap(find.text('Carry on'));
    await settle(tester);
    expect(find.byType(GameFrame), findsOne);
    await tester.pump(const Duration(seconds: 12));
    expect(sara.snapshot!.room.round, before);
    expect(sara.snapshot!.player('sara')!.isAway, isFalse);
    await friends.goHome();
  });

  testWidgets('says why a table cannot be joined', (tester) async {
    final app = await start(tester);
    final sara = await friends.open('Sara', rules: const KatRules());
    await friends.join('Omar', 'K7QX');
    app.navigation.open('/nearby');
    await settle(tester);
    expect(find.text('Kat · full'), findsOne);
    expect(find.text('Join'), findsNothing);
    await friends.ask(sara, NearbyAsk.start);
    await settle(tester);
    expect(find.text('Kat · already playing'), findsOne);
    await friends.goHome();
  });

  testWidgets('asks for the phones around only when told to', (tester) async {
    final app = await start(tester);
    fakes.nearby.allowed = NearbyAccess.mustAsk;
    app.navigation.open('/nearby');
    await settle(tester);
    expect(find.text('Works without Wi-Fi too'), findsOne);
    fakes.nearby.answer = NearbyAccess.refused;
    await tester.ensureVisible(find.text('Allow'));
    await tester.pump();
    await tester.tap(find.text('Allow'));
    await settle(tester);
    expect(find.textContaining('allow Nearby devices'), findsOne);
    await friends.goHome();
  });

  testWidgets('says who has to do what while there is no table', (
    tester,
  ) async {
    final app = await start(tester);
    app.navigation.open('/nearby');
    await settle(tester);
    expect(find.textContaining('No table yet.'), findsOne);
    await friends.goHome();
  });

  testWidgets('sees that Bluetooth was switched on', (tester) async {
    final app = await start(tester);
    fakes.nearby.allowed = NearbyAccess.off;
    app.navigation.open('/nearby');
    await settle(tester);
    expect(find.textContaining('Turn on Bluetooth'), findsOne);
    fakes.nearby.allowed = NearbyAccess.ready;
    await tester.pump(const Duration(seconds: 4));
    await settle(tester);
    expect(find.textContaining('Turn on Bluetooth'), findsNothing);
    await friends.goHome();
  });
}
