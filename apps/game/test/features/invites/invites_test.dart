import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/activities/activity_line.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/friend_samples.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/reward_samples.dart';
import '../../support/samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.profile.kept.value = aliProfile;
    fakes.progress.kept.value = sampleProgress();
    fakes.rewards
      ..invited.value = sampleInvites
      ..kept.value = sampleInviteActivities
      ..month.value = sampleCalendar;
    fakes.friends.codes['OMAR23'] = const Person(
      userId: 'omar',
      name: 'Omar',
      relation: Relation.none,
    );
  });

  Future<TestApp> start(WidgetTester tester, String at) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(at);
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> show(WidgetTester tester, Finder what) async {
    await Scrollable.ensureVisible(tester.element(what), alignment: .5);
    await tester.pumpAndSettle();
  }

  group('Inviting', () {
    testWidgets('shows the code, the steps and the friends', (tester) async {
      await start(tester, '/invite');
      expect(tester.widget<BigCode>(find.byType(BigCode)).code, 'ALI234');
      expect(find.byType(ReferralStep), findsNWidgets(3));
      expect(find.text('Omar'), findsOneWidget);
      expect(find.text('1/3 games'), findsOneWidget);
      expect(find.text('Level 5/5'), findsOneWidget);
      expect(find.text('2 joined, 1 played'), findsOneWidget);
    });

    testWidgets('collects the tiers one after the other', (tester) async {
      await start(tester, '/invite');
      expect(find.byType(ActivityLine), findsNWidgets(2));
      expect(find.text('Claim'), findsOneWidget);
    });

    testWidgets("takes a friend's code, or their link", (tester) async {
      await start(tester, '/invite');
      final field = find.byType(GameField);
      await show(tester, field);
      await tester.enterText(field, 'AB');
      await tester.tap(find.text('Use code'));
      await tester.pumpAndSettle();
      expect(
        find.text('Invite codes have 6 letters and numbers.'),
        findsOneWidget,
      );
      expect(fakes.rewards.codes, isEmpty);

      await tester.enterText(field, InviteLink.referral('OMAR23'));
      await tester.tap(find.text('Use code'));
      await tester.pump();
      expect(fakes.rewards.codes, ['OMAR23']);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('asks a guest to save first', (tester) async {
      fakes.auth.account.value = guest;
      fakes.rewards.invited.value = sampleInvites.copyWith(
        isGuest: true,
        canRedeem: false,
      );
      final app = await start(tester, '/invite');
      expect(find.byType(BigCode), findsNothing);
      await show(
        tester,
        find.text('Save your progress to get your invite code'),
      );
      await tester.tap(find.text('Save your progress to get your invite code'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/save');
    });
  });

  group('Invited', () {
    testWidgets('accepts, and leads to the gift', (tester) async {
      final app = await start(tester, '/r/OMAR23');
      expect(find.text('Omar invited you'), findsOneWidget);
      await tester.tap(find.text('Accept and get the gift'));
      await tester.pumpAndSettle();
      expect(fakes.rewards.codes, ['OMAR23']);
      expect(
        find.text('Welcome! You and Omar are friends now'),
        findsOneWidget,
      );
      await tester.tap(find.text('Open the stash'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/stash');
    });

    testWidgets('says why it did not work', (tester) async {
      fakes.rewards.failure = const RuleFailure(
        'used',
        'You already used a code.',
      );
      await start(tester, '/r/OMAR23');
      await tester.tap(find.text('Accept and get the gift'));
      await tester.pumpAndSettle();
      expect(find.text('You already used a code.'), findsOneWidget);
      expect(find.text('Invite your own friends'), findsOneWidget);
    });

    testWidgets('knows a wrong code, and your own', (tester) async {
      final app = await start(tester, '/r/NOPE23');
      expect(find.text('Invite not found'), findsOneWidget);
      fakes.friends.codes['ALI234'] = const Person(
        userId: 'ali',
        name: 'Ali',
        relation: Relation.me,
      );
      await app.open('/r/ALI234');
      await tester.pumpAndSettle();
      expect(find.text('This is your invite link'), findsOneWidget);
    });
  });
}
