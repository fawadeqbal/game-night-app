import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart' show TextField;

import '../../support/fake_services.dart';
import '../../support/friend_samples.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/room_samples.dart';
import '../../support/tournament_samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.profile.kept.value = aliProfile;
    fakes.online.everyone.value = const Online({'sara': Doing(DoingWhat.menu)});
  });

  void know(List<Person> people) {
    fakes.friends.people
      ..value = people
      ..answer = Ok(people);
  }

  Future<void> settle(WidgetTester tester, [int tenths = 8]) async {
    for (var i = 0; i < tenths; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<TestApp> start(
    WidgetTester tester, {
    String at = '/friends',
    Look look = Look.base,
  }) async {
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(at);
    await settle(tester);
    return app;
  }

  Future<void> press(WidgetTester tester, Finder what) async {
    await Scrollable.ensureVisible(tester.element(what), alignment: .5);
    await settle(tester, 2);
    await tester.tap(what);
    await settle(tester);
  }

  for (final look in Look.values) {
    testWidgets('the friend link as a QR code, for who sits right here', (
      tester,
    ) async {
      final app = await pumpApp(tester, fakes);
      await app.open('/friends');
      final button = find.bySemanticsLabel('Show a QR code');
      await Scrollable.ensureVisible(tester.element(button), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      final square = tester.widget<QrSquare>(find.byType(QrSquare));
      expect(square.link, contains('/add/'));
    });

    testWidgets('a request and a friend, ${look.name}', (tester) async {
      know(const [zara, sara]);
      await start(tester, look: look);
      await look.check(tester, 'social/friends', within: .4);
    });
  }

  testWidgets('those online come first', (tester) async {
    know(const [bilal, sara]);
    await start(tester);
    final rows = tester.widgetList<PlayerRow>(find.byType(PlayerRow));
    expect(rows.map((row) => row.name), ['Sara', 'Bilal']);
    expect(rows.map((row) => row.isGood), [true, false]);
    expect(find.text('Online now'), findsOneWidget);
  });

  testWidgets('says yes and no to requests at once', (tester) async {
    know([zara, zara.copyWith(userId: 'x', name: 'Xan', friendshipId: 'f-x')]);
    await start(tester);
    await press(tester, find.text('Decline').first);
    expect(find.text('Xan'), findsNothing);
    await press(tester, find.text('Accept'));
    expect(fakes.friends.asked, ['decline f-x', 'ask zara']);
    expect(find.text('Friend requests'), findsNothing);
    expect(find.text('Zara'), findsOneWidget);
    expect(find.text('You and Zara are friends now'), findsOneWidget);
    await settle(tester, 90);
  });

  testWidgets('finds someone, asks them, and takes it back', (tester) async {
    know(const []);
    fakes.friends.toFind = const [omar];
    await start(tester);
    expect(find.textContaining('No friends yet'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'oma');
    await settle(tester);
    await press(tester, find.text('Add'));
    expect(fakes.friends.asked, ['search oma', 'ask omar']);
    // In what was found, and under the requests sent.
    expect(find.text('Requested'), findsNWidgets(2));
    await press(tester, find.text('Requested').first);
    await press(tester, find.text('Cancel request'));
    expect(fakes.friends.asked.last, 'remove omar');
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Requests you sent'), findsNothing);
    await settle(tester, 90);
  });

  testWidgets('searches for the code in a pasted link', (tester) async {
    know(const []);
    await start(tester);
    await tester.enterText(find.byType(TextField), InviteLink.friend('9ABR5V'));
    await settle(tester);
    expect(fakes.friends.asked, ['search 9ABR5V']);
  });

  testWidgets('people played with can be asked', (tester) async {
    know(const []);
    fakes.friends.played.answer = Ok([omar.copyWith(gamesTogether: 3)]);
    await start(tester);
    expect(find.text('3 games together'), findsOneWidget);
    await press(tester, find.text('Add'));
    expect(fakes.friends.asked, ['ask omar']);
    await settle(tester, 90);
  });

  testWidgets('invites a friend to an open room or tournament', (tester) async {
    know(const [sara]);
    fakes.rooms.own = [
      ownRoom('ROOM23'),
      ownRoom('ROOM24', name: 'Busy', status: RoomStatus.playing),
    ];
    fakes.tournaments.own.answer = Ok([cupInList(sampleCup())]);
    await start(tester);
    await press(tester, find.text('Invite'));
    expect(find.text('Friday night'), findsOneWidget);
    expect(find.text('Busy'), findsNothing);
    final rows = find.descendant(
      of: find.byType(GameSheet),
      matching: find.byType(PlayerRow),
    );
    expect(rows, findsNWidgets(2));
    Finder inviteIn(Finder row) =>
        find.descendant(of: row, matching: find.text('Invite'));
    await press(tester, inviteIn(rows.first));
    expect(fakes.friends.asked, ['sara to ROOM23']);
    expect(find.text('Invited ✓'), findsOneWidget);

    fakes.friends.failure = const NetworkFailure();
    await press(tester, inviteIn(rows.last));
    expect(find.text('Invited ✓'), findsOneWidget);
    await settle(tester, 90);
  });

  testWidgets('removes a friend after a second tap', (tester) async {
    know(const [sara]);
    await start(tester);
    await press(tester, find.byType(MoreButton));
    await press(tester, find.text('Remove friend'));
    expect(fakes.friends.asked, isEmpty);
    await tester.tap(find.text('Tap again to remove Sara'));
    await settle(tester);
    expect(fakes.friends.asked, ['remove sara']);
    expect(find.byType(PlayerRow), findsNothing);
    await settle(tester, 90);
  });

  testWidgets("a friend's game is there to watch", (tester) async {
    know(const [sara, bilal]);
    fakes.friends.live.answer = const Ok([saraPlays]);
    final app = await start(tester);
    expect(find.text('Live now'), findsOneWidget);
    expect(find.text('Carrom · Late night'), findsOneWidget);
    expect(find.text('Playing now'), findsOneWidget);
    await press(tester, find.byType(MoreButton).first);
    await press(tester, find.text('Watch live'));
    expect(app.path.last, '/room/SARA23');

    await app.open('/friends');
    await settle(tester);
    await press(tester, find.text('Watch'));
    expect(app.path.last, '/room/SARA23');
  });

  testWidgets('a game that is over goes away', (tester) async {
    know(const [sara]);
    fakes.friends.live.answer = const Ok([saraPlays]);
    await start(tester);
    fakes.friends.live.answer = const Ok([]);
    await tester.pump(const Duration(seconds: 21));
    await settle(tester);
    expect(find.text('Live now'), findsNothing);
    expect(find.text('Playing now'), findsNothing);
  });

  group('a friend link', () {
    testWidgets('asks to be friends', (tester) async {
      know(const []);
      fakes.friends.codes['OMAR23'] = omar;
      final app = await start(tester, at: '/add/OMAR23');
      expect(find.text('Omar'), findsOneWidget);
      await press(tester, find.widgetWithText(GameButton, 'Add friend'));
      expect(fakes.friends.asked, ['ask omar']);
      expect(app.path.last, '/friends');
      await settle(tester, 90);
    });

    testWidgets('of a friend invites them', (tester) async {
      know(const [sara]);
      fakes.friends.codes['SARA23'] = sara;
      await start(tester, at: '/add/SARA23');
      expect(find.text("You're already friends"), findsOneWidget);
      await press(tester, find.text('Invite to a game'));
      expect(find.byType(GameSheet), findsOneWidget);
    });

    testWidgets('of nobody', (tester) async {
      await start(tester, at: '/add/NOPE23');
      expect(find.text('Player not found'), findsOneWidget);
    });
  });
}
