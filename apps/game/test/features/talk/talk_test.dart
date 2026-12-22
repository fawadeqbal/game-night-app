import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

RoomSnapshot _game() => RoomSnapshot(
  room: sampleRoom(
    code: 'MKEM2K',
    name: 'Friday night',
    status: RoomStatus.playing,
    rules: const GameRules.doubleSix(results: 3, timer: 15, rerolls: 1),
  ).copyWith(round: 1, turnSeat: 0),
  players: const [aliInRoom, saraInRoom],
);

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<TestApp> open(
    WidgetTester tester, {
    RoomSnapshot? room,
    Look look = Look.base,
    Locale locale = const Locale('en'),
  }) async {
    fakes.progress.kept.value ??= sampleProgress(coins: 12480, gems: 36);
    fakes.rooms.current =
        room ?? sampleLobby(players: const [aliInRoom, saraInRoom]);
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    app.navigation.open('/room/mkem2k');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 2));
    return app;
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Finder chat() => find.bySemanticsLabel(RegExp('^Chat'));
  Finder smile() => find.bySemanticsLabel('Send an emote');

  /// As in the web's shots.
  void talkALittle() {
    fakes.room
      ..says(saraInRoom, 'Ready when you are')
      ..says(saraInRoom, 'Winner buys the chai, and the loser makes it')
      ..says(aliInRoom, 'Deal!')
      ..says(aliInRoom, '🔥', kind: RoomMessageKind.emote)
      ..says(saraInRoom, 'lucky', kind: RoomMessageKind.sticker);
  }

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('chat (${look.name})', (tester) async {
        await open(tester, look: look);
        await tap(tester, chat());
        await look.check(tester, 'chat/chat-empty', within: .2);
        talkALittle();
        await tester.pump(const Duration(seconds: 5));
        await look.check(tester, 'chat/chat', within: .2);
      });

      testWidgets('stickers (${look.name})', (tester) async {
        await open(tester, look: look);
        await tap(tester, chat());
        await tap(tester, find.text('Stickers'));
        await look.check(tester, 'chat/chat-stickers', within: .31);
      });

      testWidgets('a new message in the lobby (${look.name})', (tester) async {
        await open(tester, look: look);
        fakes.room.says(saraInRoom, 'Good luck');
        await tester.pump(const Duration(milliseconds: 300));
        await look.check(tester, 'chat/lobby-new-message', within: .16);
        await tester.pump(const Duration(seconds: 5));
      });

      testWidgets('emotes (${look.name})', (tester) async {
        await open(tester, room: _game(), look: look);
        await tap(tester, smile());
        await look.check(tester, 'chat/emotes', within: .08);
        await tap(tester, find.bySemanticsLabel('Send 🔥'));
        await tester.pump(const Duration(milliseconds: 400));
        await look.check(tester, 'chat/emote-sent', within: .12);
        await tester.pump(const Duration(seconds: 4));
      });

      testWidgets('in Urdu (${look.name})', (tester) async {
        await open(tester, look: look, locale: const Locale('ur'));
        talkALittle();
        await tap(tester, find.byType(RoomStripButton).first);
        await tap(tester, find.text('اسٹیکر'));
        await tester.pump(const Duration(seconds: 5));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('the chat', () {
    testWidgets('shows a message at once, once', (tester) async {
      await open(tester);
      await tap(tester, chat());
      final answer = fakes.rooms.wait = Completer();
      await tester.enterText(find.byType(TextField), '  Salam!  ');
      await tap(tester, find.text('Send'));
      expect(find.text('Salam!'), findsOneWidget);
      expect(tester.widget<ChatLine>(find.byType(ChatLine)).isSending, isTrue);
      expect(fakes.rooms.asked, contains('say text Salam!'));
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );

      fakes.room.says(aliInRoom, 'Salam!');
      answer.complete();
      await tester.pump();
      expect(tester.widget<ChatLine>(find.byType(ChatLine)).isSending, isFalse);
    });

    testWidgets('gives the words back when they were refused', (tester) async {
      await open(tester);
      await tap(tester, chat());
      fakes.rooms.sayFailure = const RuleFailure('slow', 'Slow down a little');
      await tester.enterText(find.byType(TextField), 'Hello');
      await tap(tester, find.text('Send'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ChatLine), findsNothing);
      expect(find.text('Slow down a little'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Hello',
      );
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('counts what is new until it is opened', (tester) async {
      await open(tester);
      fakes.room
        ..says(saraInRoom, 'From before', isOld: true)
        ..says(saraInRoom, 'One')
        ..says(saraInRoom, 'Two');
      await tester.pump();
      expect(find.bySemanticsLabel('Chat, 2 new messages'), findsOneWidget);
      expect(find.text('From before'), findsNothing);
      await tap(tester, chat());
      expect(find.text('From before'), findsOneWidget);
      Navigator.of(tester.element(find.byType(ChatPanel))).pop();
      await tester.pump(const Duration(seconds: 1));
      expect(find.bySemanticsLabel('Chat'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(TalkPop), findsNothing);
    });

    testWidgets('puts a name only over the first of a run', (tester) async {
      await open(tester);
      talkALittle();
      await tap(tester, chat());
      final lines = tester.widgetList<ChatLine>(
        find.byType(ChatLine, skipOffstage: false),
      );
      expect(lines.map((line) => line.name).nonNulls, hasLength(3));
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('has the stickers of a pack the player owns', (tester) async {
      fakes.progress.kept.value = sampleProgress().copyWith(
        owned: {'stickers:party'},
      );
      await open(tester);
      await tap(tester, chat());
      await tap(tester, find.text('Stickers'));
      expect(find.text('Unlock it in the locker'), findsOneWidget);
      final clutch = find.bySemanticsLabel('Send Clutch!');
      await tester.ensureVisible(clutch);
      await tap(tester, clutch);
      expect(fakes.rooms.asked, contains('say sticker clutch'));
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('stays above the keyboard', (tester) async {
      await open(tester, look: Look.small);
      await tap(tester, chat());
      talkALittle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byType(TextField)).bottom,
        lessThan(667 - 300),
      );
    });
  });

  group('emotes', () {
    Future<void> gets(WidgetTester tester, String id, {String? from}) async {
      fakes.room.tell(
        RoomUpdate.signalled(
          RoomSignal.emote(
            emoteId: id,
            userId: from ?? saraInRoom.userId,
            name: 'Sara',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('go to everyone, not too often', (tester) async {
      await open(tester, room: _game());
      await tap(tester, smile());
      await tap(tester, find.text('Good game'));
      expect(fakes.room.sent, [
        const RoomSignal.emote(emoteId: 'p_gg', userId: 'ali', name: 'Ali'),
      ]);
      expect(find.byType(TalkPop), findsOneWidget);

      await tap(tester, smile());
      await tap(tester, find.text('So close!'));
      expect(fakes.room.sent, hasLength(1));
      expect(find.text('One emote every 2 seconds'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('show for a moment, one at a time each', (tester) async {
      await open(tester, room: _game());
      await gets(tester, 'e_fire');
      await gets(tester, 'e_clap');
      expect(find.byType(TalkPop), findsOneWidget);
      expect(find.text('🔥'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TalkPop), findsNothing);
    });

    testWidgets("from strangers and unknown ones don't show", (tester) async {
      await open(tester, room: _game());
      await gets(tester, 'e_fire', from: 'nobody');
      await gets(tester, 'e_nonsense');
      expect(find.byType(TalkPop), findsNothing);
    });

    testWidgets('of others can be switched off', (tester) async {
      fakes.settings.values['emotes'] = 'off';
      await open(tester, room: _game());
      await gets(tester, 'e_fire');
      fakes.room.says(saraInRoom, '🎉', kind: RoomMessageKind.emote);
      await tester.pump();
      expect(find.byType(TalkPop), findsNothing);
      fakes.room.says(saraInRoom, 'Words still do');
      await tester.pump();
      expect(find.text('Words still do'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('come from the server when it has its own', (tester) async {
      fakes.config.keptEmotes.value = const [QuickEmote('e_new', '🎲')];
      await open(tester, room: _game());
      await tap(tester, smile());
      expect(find.text('🎲'), findsOneWidget);
      expect(find.text('🔥'), findsNothing);
    });

    testWidgets('need someone to see them', (tester) async {
      final alone = _game();
      await open(tester, room: alone.copyWith(players: const [aliInRoom]));
      expect(smile(), findsNothing);
    });
  });
}
