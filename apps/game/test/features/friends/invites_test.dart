import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/notice_samples.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() => fakes = FakeServices(account: ali));

  group('a card slides in', () {
    testWidgets('for a new invite, once', (tester) async {
      final app = await pumpApp(tester, fakes);
      expect(find.byType(NoticeCard), findsNothing);
      fakes.friends.invited.value = [inviteFrom('Sara')];
      await tester.pumpAndSettle();
      expect(find.text('Sara invited you to play'), findsOne);
      expect(find.text('Late night'), findsOne);
      expect(fakes.friends.asked, ['dismiss invite-Sara']);

      await tester.pump(const Duration(seconds: 16));
      await tester.pumpAndSettle();
      expect(find.byType(NoticeCard), findsNothing);
      await app.open('/settings');
      expect(find.byType(NoticeCard), findsNothing);
    });

    testWidgets('and leads to the room', (tester) async {
      final app = await pumpApp(tester, fakes);
      fakes.friends.invited.value = [inviteFrom('Sara')];
      await tester.pumpAndSettle();
      await tester.tap(find.text('Join').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(app.path.last, startsWith('/join/ROOM23'));
      expect(find.byType(NoticeCard), findsNothing);
    });

    testWidgets('a swipe up puts it away', (tester) async {
      await pumpApp(tester, fakes);
      fakes.friends.invited.value = [inviteFrom('Sara')];
      await tester.pumpAndSettle();
      await tester.fling(find.text('Late night'), const Offset(0, -80), 900);
      await tester.pumpAndSettle();
      expect(find.byType(NoticeCard), findsNothing);
    });

    testWidgets('two at most, then the next', (tester) async {
      await pumpApp(tester, fakes);
      fakes.friends.invited.value = [
        inviteFrom('Sara'),
        inviteFrom('Hina'),
        inviteFrom('Omar'),
      ];
      await tester.pumpAndSettle();
      expect(find.byType(NoticeCard), findsNWidgets(2));
      expect(find.text('Omar invited you to play'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Dismiss').first);
      await tester.pumpAndSettle();
      expect(find.text('Omar invited you to play'), findsOne);
      expect(find.byType(NoticeCard), findsNWidgets(2));
    });

    testWidgets('after a game, not over it', (tester) async {
      final app = await pumpApp(tester, fakes);
      app.navigation.open('/cpu/ludo');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      fakes.friends.invited.value = [inviteFrom('Sara')];
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(NoticeCard), findsNothing);
      app.navigation.home();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(NoticeCard), findsOne);
      await tester.pump(const Duration(seconds: 16));
      await tester.pumpAndSettle();
    });

    testWidgets('for a game that goes on without them', (tester) async {
      final app = await pumpApp(tester, fakes);
      await app.open('/settings');
      fakes.ongoing.going = const [
        OngoingRoom(
          id: 'r1',
          code: 'LUDO24',
          name: 'Family game',
          status: RoomStatus.playing,
          kind: RoomKind.casual,
        ),
      ];
      fakes.connectivity.online.value = false;
      await tester.pumpAndSettle();
      fakes.connectivity.online.value = true;
      await tester.pumpAndSettle();
      expect(find.text('Your game is still on'), findsOne);
      await tester.tap(find.text('Go back'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(app.path.last, '/room/LUDO24');
    });
  });

  group('invites wait', () {
    setUp(() {
      fakes.friends.invited.value = [
        inviteFrom('Sara').copyWith(dismissed: true),
        inviteFrom(
          'Hina',
          title: 'Friday Cup',
          isTournament: true,
        ).copyWith(dismissed: true),
        // That room closed long ago.
        inviteFrom(
          'Omar',
          title: 'Old room',
          ago: const Duration(days: 3),
        ).copyWith(dismissed: true),
      ];
    });

    testWidgets('with the rooms', (tester) async {
      await pumpApp(tester, fakes).then((app) => app.open('/rooms'));
      expect(find.text('Invitations'), findsOne);
      expect(find.text('Late night'), findsOne);
      expect(find.text('Friday Cup'), findsNothing);
      expect(find.text('Old room'), findsNothing);
      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();
      expect(find.text('Invitations'), findsNothing);
      expect(fakes.friends.asked, ['decline invite invite-Sara']);
    });

    testWidgets('and with the tournaments', (tester) async {
      await pumpApp(tester, fakes).then((app) => app.open('/tournaments'));
      expect(find.text('Friday Cup'), findsOne);
      expect(find.text('See and join'), findsOne);
      expect(find.text('Late night'), findsNothing);
    });
  });
}
