import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/club_samples.dart';
import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<void> settle(WidgetTester tester, [int tenths = 8]) async {
    for (var i = 0; i < tenths; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<TestApp> start(
    WidgetTester tester, {
    String at = '/clubs',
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
    testWidgets('no club yet, ${look.name}', (tester) async {
      await start(tester, look: look);
      await look.check(tester, 'competitive/clubs', within: .24);
    });
  }

  testWidgets('starts a club, which shows at once', (tester) async {
    fakes.clubs.after = (_) => lionsClub();
    await start(tester);
    await press(tester, find.text('Start a club'));
    final create = find.widgetWithText(GameButton, 'Create club');
    expect(tester.widget<GameButton>(create).onPressed, isNull);
    final fields = find.descendant(
      of: find.byType(GameSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, 'Lahore Lions');
    await tester.enterText(fields.last, 'l-hr');
    await settle(tester);
    await press(tester, find.bySemanticsLabel('Lion'));
    await press(tester, create);
    expect(fakes.clubs.asked, ['create Lahore Lions LHR lion']);
    expect(find.byType(GameSheet), findsNothing);
    expect(find.byType(ClubHero), findsOneWidget);
    expect(
      find.text('Your club is ready. Invite your friends!'),
      findsOneWidget,
    );
    await settle(tester, 60);
  });

  testWidgets('says why a club could not be made', (tester) async {
    await start(tester);
    await press(tester, find.text('Start a club'));
    final fields = find.descendant(
      of: find.byType(GameSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, 'Lahore Lions');
    await tester.enterText(fields.last, 'LHR');
    await settle(tester);
    fakes.clubs.failure = const NetworkFailure();
    await press(tester, find.widgetWithText(GameButton, 'Create club'));
    expect(find.byType(GameSheet), findsOneWidget);
    expect(find.byType(Notice), findsOneWidget);
  });

  testWidgets('finds a club once the typing stops', (tester) async {
    fakes.clubs.toFind = const [kings];
    fakes.clubs.others['club-kings'] = FakeKept(kingsClub(myClubId: null));
    final app = await start(tester);
    final field = find.byType(TextField);
    await tester.enterText(field, 'k');
    await settle(tester);
    expect(fakes.clubs.asked, isEmpty);
    await tester.enterText(field, 'ka');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(field, 'kar');
    await settle(tester);
    expect(fakes.clubs.asked, ['search kar']);
    await press(tester, find.byType(ClubRow));
    expect(app.path.last, '/club/club-kings');
    expect(find.text('Karachi Kings'), findsOneWidget);
    // Only a club's owner can challenge.
    expect(find.textContaining('Challenge'), findsNothing);
    expect(find.text('Invite members'), findsNothing);
  });

  testWidgets('says when no club is found', (tester) async {
    await start(tester);
    await tester.enterText(find.byType(TextField), 'zz');
    await settle(tester);
    expect(find.text('No clubs found.'), findsOneWidget);
  });

  testWidgets('the month marks the own club', (tester) async {
    fakes.clubs.mine.answer = Ok(lionsClub());
    fakes.clubs.top.answer = const Ok(topClubs);
    await start(tester);
    final rows = tester.widgetList<ClubRow>(find.byType(ClubRow));
    expect(rows.map((row) => row.isMine), [false, true]);
    expect(rows.map((row) => row.points), ['51', '42']);
    expect(
      find.text(
        '3 members · 42 points in December 2026 · #2 this month · 1 club win',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the owner removes a member after a second tap', (tester) async {
    fakes.clubs.mine.answer = Ok(lionsClub());
    fakes.clubs.after = (club) =>
        club!.copyWith(members: club.members.sublist(0, 2));
    await start(tester);
    expect(find.text('Manage'), findsNWidgets(2));
    await press(tester, find.text('Manage').last);
    await press(tester, find.text('Remove from the club'));
    expect(fakes.clubs.asked, isEmpty);
    await tester.tap(find.text('Tap again to remove'));
    await settle(tester);
    expect(fakes.clubs.asked, ['remove omar']);
    expect(find.text('Omar'), findsNothing);
    expect(find.text('Omar was removed'), findsOneWidget);
    await settle(tester, 60);
  });

  testWidgets('hands the club over, and it comes back when that fails', (
    tester,
  ) async {
    fakes.clubs.mine.answer = Ok(lionsClub());
    fakes.clubs.failure = const NetworkFailure();
    await start(tester);
    await press(tester, find.text('Manage').first);
    await press(tester, find.text('Make owner'));
    await tester.tap(find.text('Tap again to hand it over'));
    await settle(tester);
    expect(fakes.clubs.asked, ['owner sara']);
    expect(find.text('Manage'), findsNWidgets(2));

    fakes.clubs
      ..failure = null
      ..after = (_) => lionsClub(owner: 'sara');
    await settle(tester, 60);
    await press(tester, find.text('Manage').first);
    await press(tester, find.text('Make owner'));
    await tester.tap(find.text('Tap again to hand it over'));
    await settle(tester);
    expect(find.text('Manage'), findsNothing);
    expect(find.text('Sara owns the club now'), findsOneWidget);
    await settle(tester, 60);
  });

  testWidgets('leaves with a second tap', (tester) async {
    fakes.clubs.mine.answer = Ok(lionsClub(owner: 'sara'));
    fakes.clubs.after = (_) => null;
    await start(tester);
    expect(find.text('Manage'), findsNothing);
    await press(tester, find.text('Leave club'));
    await tester.tap(find.text('Tap again to leave'));
    await settle(tester);
    expect(fakes.clubs.asked, ['leave']);
    expect(find.text('Join a club or start one'), findsOneWidget);
    await settle(tester, 60);
  });

  testWidgets('the last one closes it', (tester) async {
    fakes.clubs.mine.answer = Ok(
      lionsClub(members: [clubMember('ali', 'Ali', isOwner: true)]),
    );
    await start(tester);
    await press(tester, find.text('Leave club'));
    expect(find.text('Tap again to close the club'), findsOneWidget);
    await settle(tester, 50);
  });

  testWidgets('an owner challenges another club', (tester) async {
    fakes.clubs.mine.answer = Ok(lionsClub());
    fakes.clubs.others['club-kings'] = FakeKept(kingsClub());
    final app = await start(tester, at: '/club/club-kings');
    await press(tester, find.text('Challenge Karachi Kings'));
    await press(tester, find.text('Create the match'));
    expect(fakes.clubs.asked, ['challenge club-kings doubleSix']);
    expect(app.path.last, '/t/CUP234');
    await settle(tester, 60);
  });

  testWidgets('a match opens its tournament', (tester) async {
    fakes.clubs.mine.answer = Ok(lionsClub());
    final app = await start(tester);
    expect(find.text('Sign-up is open'), findsOneWidget);
    expect(find.text('Won'), findsOneWidget);
    await press(tester, find.text('Open').first);
    expect(app.path.last, '/t/CUP234');
  });

  testWidgets('a club that is gone', (tester) async {
    await start(tester, at: '/club/club-gone');
    expect(find.text('Club not found'), findsOneWidget);
  });

  group('an invite', () {
    ClubPreview invite({bool isMember = false, bool inAClub = false}) =>
        ClubPreview(
          badge: lions,
          code: 'CLUB23',
          isMember: isMember,
          inAClub: inAClub,
        );

    testWidgets('joins', (tester) async {
      fakes.clubs
        ..found = invite()
        ..after = (_) => lionsClub(owner: 'sara');
      final app = await start(tester, at: '/cj/CLUB23');
      await press(tester, find.text('Join club'));
      expect(fakes.clubs.asked, ['join CLUB23']);
      expect(app.path.last, '/clubs');
      expect(find.byType(ClubHero), findsOneWidget);
      await settle(tester, 60);
    });

    testWidgets('waits for who is in another club', (tester) async {
      fakes.clubs.found = invite(inAClub: true);
      final app = await start(tester, at: '/cj/CLUB23');
      expect(find.text('Join club'), findsNothing);
      await press(tester, find.text('My club'));
      expect(app.path.last, '/clubs');
    });

    testWidgets('to the own club opens it', (tester) async {
      fakes.clubs
        ..found = invite(isMember: true, inAClub: true)
        ..mine.answer = Ok(lionsClub());
      final app = await start(tester, at: '/cj/CLUB23');
      expect(app.path.last, '/clubs');
    });

    testWidgets('with a wrong code', (tester) async {
      await start(tester, at: '/cj/NOPE23');
      expect(find.text('Club not found'), findsOneWidget);
    });
  });
}
