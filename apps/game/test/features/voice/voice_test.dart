import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:gn_voice/gn_voice.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<TestApp> start(
    WidgetTester tester, {
    Look look = Look.base,
    RoomSnapshot? room,
    Locale locale = const Locale('en'),
  }) async {
    look.wear(tester, fakes);
    fakes.rooms.current =
        room ?? sampleLobby(players: const [aliInRoom, saraInRoom]);
    final app = await pumpApp(tester, fakes, locale: locale);
    await app.open('/room/mkem2k');
    await tester.pump(const Duration(seconds: 1));
    return app;
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  void says(
    RoomPlayer player,
    String what, [
    Map<String, Object?> more = const {},
  ]) => fakes.room.tell(
    RoomUpdate.signalled(
      RoomSignal.voice({
        't': what,
        'from': player.userId,
        'sid': 'one ${player.userId}',
        'at': 1,
        'name': player.name,
        ...more,
      }),
    ),
  );

  Iterable<Object?> sent() => [
    for (final signal in fakes.room.sent)
      if (signal case VoiceSignal(:final data)) data['t'],
  ];

  Finder named(String label) => find.bySemanticsLabel(label);

  Set<String> talking(WidgetTester tester) => {
    for (final avatar in tester.widgetList<GameAvatar>(find.byType(GameAvatar)))
      if (avatar.isTalking) avatar.name,
  };

  for (final look in Look.values) {
    testWidgets('joins, and shows who is in it (${look.name})', (tester) async {
      await start(tester, look: look);
      await tap(tester, named('Join voice chat'));
      says(saraInRoom, 'hello');
      await tester.pump();
      expect(named('In voice: You, Sara. Tap to see everyone'), findsOne);
      expect(find.text('You are in voice. Tap the mic to mute.'), findsOne);
      expect(fakes.voice.mic!.isOn, isTrue);
      await tester.pump(const Duration(seconds: 5));
      fakes.voice.links.single.loudness = (mine: 0, theirs: .4);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(talking(tester), {'Sara'});
      await tap(tester, named('In voice: You, Sara. Tap to see everyone'));
      expect(find.text('Ali (you)'), findsNWidgets(2));
      expect(find.text('Mic on'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('in Urdu, with a full strip', (tester) async {
    await start(tester, look: Look.values.last, locale: const Locale('ur'));
    await tap(tester, find.text('آواز'));
    for (final player in const [saraInRoom]) {
      says(player, 'hello');
    }
    await tester.pump();
    expect(find.byType(VoiceFaces), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mutes, and hangs up', (tester) async {
    await start(tester);
    await tap(tester, named('Join voice chat'));
    await tap(tester, named('Mute'));
    expect(fakes.voice.mic!.isOn, isFalse);
    expect(sent().last, 'mute');
    await tap(tester, named('Leave voice'));
    expect(sent().last, 'bye');
    expect(fakes.voice.mic!.isClosed, isTrue);
    expect(fakes.voice.isInCall, isFalse);
    expect(named('Join voice chat'), findsOne);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('tells how many talk before one joins', (tester) async {
    await start(tester);
    says(saraInRoom, 'ping');
    await tester.pump();
    expect(named('Join voice chat. 1 player is in it'), findsOne);
    // Gone without a word.
    await tester.pump(const Duration(seconds: 21));
    expect(named('Join voice chat'), findsOne);
  });

  testWidgets('without a microphone one listens, and hears why', (
    tester,
  ) async {
    fakes.voice.problem = MicProblem.refused;
    await start(tester);
    await tap(tester, named('Join voice chat'));
    expect(find.textContaining("can't use the microphone"), findsOne);
    fakes.voice.problem = null;
    await tap(tester, named('Turn the microphone on'));
    expect(named('Mute'), findsOne);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('can be cancelled while the phone asks', (tester) async {
    fakes.voice.asking = Completer();
    await start(tester);
    await tap(tester, named('Join voice chat'));
    await tap(tester, named('Joining voice. Tap to cancel'));
    expect(named('Join voice chat'), findsOne);
    fakes.voice.asking!.complete();
    await tester.pump();
    expect(fakes.voice.mic!.isClosed, isTrue);
    expect(sent(), isEmpty);
  });

  testWidgets('a muted player is not heard', (tester) async {
    await start(tester);
    await tap(tester, named('Join voice chat'));
    says(saraInRoom, 'hello');
    await tester.pump();
    await tap(tester, named('In voice: You, Sara. Tap to see everyone'));
    await tap(tester, find.text('Mic on').last);
    await tap(tester, find.text('Mute Sara'));
    expect(fakes.voice.links.single.isHeard, isFalse);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('goes on in the game, and ends with the room', (tester) async {
    final app = await start(tester);
    await tap(tester, named('Join voice chat'));
    says(saraInRoom, 'hello');
    await tester.pump(const Duration(seconds: 5));
    await app.open('/');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(fakes.voice.isInCall, isFalse);
    expect(fakes.voice.links.single.isClosed, isTrue);
  });

  testWidgets('friends who watch a game have no voice', (tester) async {
    await start(tester, room: sampleLobby(players: const [saraInRoom]));
    expect(named('Join voice chat'), findsNothing);
  });
}
