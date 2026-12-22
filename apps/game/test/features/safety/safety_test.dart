import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/friend_samples.dart';
import '../../support/looks.dart';
import '../../support/profile_samples.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress();
    fakes.friends.kept.value = const [];
    fakes.friends.people.value = const [];
    fakes.profile
      ..kept.value = aliProfile
      ..them.value = sampleProfile(relation: Relation.none);
  });

  Future<TestApp> start(WidgetTester tester, String at) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(at);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    return app;
  }

  Future<void> press(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pump();
    await tester.tap(what);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  group('in a room', () {
    Future<void> chat(WidgetTester tester) async {
      fakes.rooms.current = sampleLobby(players: const [aliInRoom, saraInRoom]);
      await start(tester, '/room/mkem2k');
      fakes.room.says(saraInRoom, 'You are all bad');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel(RegExp('^Chat')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('a muted player is gone from the chat, and stays quiet', (
      tester,
    ) async {
      await chat(tester);
      await press(tester, find.text('You are all bad').last);
      await press(tester, find.text('Mute Sara'));
      expect(find.byType(ChatLine), findsNothing);
      fakes.room
        ..says(saraInRoom, 'Hello?')
        ..says(saraInRoom, '🔥', kind: RoomMessageKind.emote);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Hello?'), findsNothing);
      expect(find.text('🔥'), findsOne, reason: 'only the key to send it');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a report says which room', (tester) async {
      await chat(tester);
      await press(tester, find.text('You are all bad').last);
      await press(tester, find.text('Report Sara'));
      await press(tester, find.text('Rude or abusive chat'));
      await press(tester, find.text('Send report'));
      expect(fakes.profile.done, ['report sara abuse in MKEM2K']);
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('blocking', () {
    testWidgets('takes a second tap, and can be undone', (tester) async {
      final app = await start(tester, '/u/sara');
      await press(tester, find.text('Mute, block or report'));
      await press(tester, find.text('Block Sara'));
      expect(fakes.friends.asked, isEmpty);
      await press(tester, find.text('Tap again to block Sara'));
      expect(fakes.friends.asked, ['block sara']);
      expect(find.text('You blocked this player'), findsOne);
      expect(find.text('Add friend'), findsNothing);
      await tester.pump(const Duration(seconds: 5));

      await app.open('/settings');
      await tester.pump(const Duration(seconds: 1));
      await press(tester, find.text('Muted and blocked players'));
      await press(tester, find.text('Unblock'));
      expect(fakes.friends.asked.last, 'unblock sara');
      expect(find.textContaining('Nobody.'), findsOne);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('says so when it did not work', (tester) async {
      fakes.friends.failure = const NetworkFailure();
      await start(tester, '/u/sara');
      await press(tester, find.text('Mute, block or report'));
      await press(tester, find.text('Block Sara'));
      await press(tester, find.text('Tap again to block Sara'));
      expect(find.text('You blocked this player'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('is not offered before the server can', (tester) async {
      fakes.friends.kept.value = null;
      await start(tester, '/u/sara');
      await press(tester, find.text('Mute, block or report'));
      expect(find.text('Mute Sara'), findsOne);
      expect(find.text('Block Sara'), findsNothing);
    });
  });
}
