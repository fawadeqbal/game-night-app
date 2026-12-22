import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/friend_samples.dart';
import '../../support/history_samples.dart';
import '../../support/looks.dart';
import '../../support/profile_samples.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(level: 3, intoLevel: 40);
    fakes.profile
      ..kept.value = aliProfile
      ..theirStanding.value = sampleStanding
      ..them.value = sampleProfile(
        userId: 'ali',
        name: 'Ali',
        relation: Relation.me,
      );
  });

  Future<TestApp> start(WidgetTester tester, [String at = '/profile']) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(at);
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> press(WidgetTester tester, Finder what) async {
    // In the middle: the bar covers the top.
    await Scrollable.ensureVisible(tester.element(what), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Finder tile(String value, String label) => find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(FigureTile)),
    matching: find.text(value),
  );

  group('your own', () {
    testWidgets('level, figures, trophies and badges', (tester) async {
      await start(tester);
      expect(find.text('60 XP to level 4'), findsOne);
      expect(tile('31', 'Games'), findsOne);
      expect(tile('14', 'Wins'), findsOne);
      expect(tile('45%', 'Win rate'), findsOne);
      expect(find.text('Winter cup'), findsOne);
      expect(find.textContaining('Runner-up to Hina'), findsOne);
      expect(find.text('9 of 13'), findsOne);
      expect(find.text('14 of 50'), findsOne);
    });

    testWidgets('a new player is told how to start', (tester) async {
      fakes.profile.them.value = freshProfile();
      await start(tester);
      expect(
        find.textContaining('Win a tournament and it shows up here.'),
        findsOne,
      );
      expect(find.text('0 of 13'), findsOne);
    });

    testWidgets('it is there without a connection', (tester) async {
      fakes.connectivity.online.value = false;
      await start(tester);
      expect(tile('31', 'Games'), findsOne);
    });

    testWidgets('a figure shows its games, and a game its scorecard', (
      tester,
    ) async {
      fakes.history
        ..theirs = [
          for (final game in someGames.take(2))
            (record: game, dice: const DiceRecords()),
        ]
        ..record = someGames.first;
      final app = await start(tester);
      await press(tester, find.text('Wins'));
      expect(find.byType(GameRow), findsNWidgets(2));
      await press(tester, find.byType(GameRow).first);
      expect(app.path.last, '/game/g5');
    });

    testWidgets('a badge says what is left', (tester) async {
      await start(tester);
      await press(tester, find.text('Dice royalty'));
      expect(find.text('14 of 50'), findsNWidgets(2));
    });

    testWidgets('a guest saves first, before a photo too', (tester) async {
      fakes = FakeServices(account: guest)
        ..progress.kept.value = sampleProgress()
        ..profile.them.value = freshProfile();
      final app = await start(tester);
      expect(find.text('Save your progress'), findsOne);
      await tester.tap(find.bySemanticsLabel('Change photo'));
      await tester.pumpAndSettle();
      expect(find.text('Save your progress to add a photo'), findsOne);
      await tester.tap(find.text('Save your progress').last);
      await tester.pumpAndSettle();
      expect(app.path.last, '/save');
    });
  });

  group('the photo', () {
    Future<void> open(WidgetTester tester) async {
      await start(tester);
      await tester.tap(find.bySemanticsLabel('Change photo'));
      await tester.pumpAndSettle();
    }

    testWidgets('is chosen and saved in place of the old one', (tester) async {
      fakes.profile.kept.value = aliProfile.copyWith(photo: 'old.jpg');
      await open(tester);
      await tester.tap(find.widgetWithText(GameButton, 'Change photo'));
      await tester.pumpAndSettle();
      expect(fakes.profile.done, ['photo 12 for old.jpg']);
      expect(find.textContaining('Photo saved'), findsOne);
      expect(find.text('Your photo'), findsNothing);
    });

    testWidgets('nothing chosen, nothing sent', (tester) async {
      fakes.photos.picture = null;
      await open(tester);
      await tester.tap(find.text('Choose a photo'));
      await tester.pumpAndSettle();
      expect(fakes.profile.done, isEmpty);
      expect(find.text('Your photo'), findsOne);
    });

    testWidgets('a file that is no picture', (tester) async {
      fakes.photos.isBroken = true;
      await open(tester);
      await tester.tap(find.text('Choose a photo'));
      await tester.pumpAndSettle();
      expect(find.textContaining("couldn't be opened"), findsOne);
    });

    testWidgets('it stays open when saving fails', (tester) async {
      fakes.profile.failure = const NetworkFailure();
      await open(tester);
      await tester.tap(find.text('Choose a photo'));
      await tester.pumpAndSettle();
      expect(find.byType(Notice), findsOne);
      expect(find.text('Your photo'), findsOne);
    });

    testWidgets('is removed on a second tap', (tester) async {
      fakes.profile.kept.value = aliProfile.copyWith(photo: 'old.jpg');
      await open(tester);
      await tester.tap(find.text('Remove photo'));
      await tester.pumpAndSettle();
      expect(fakes.profile.done, isEmpty);
      await tester.tap(find.text('Tap again to remove'));
      await tester.pumpAndSettle();
      expect(fakes.profile.done, ['remove old.jpg']);
    });
  });

  group("someone else's", () {
    setUp(() {
      fakes.profile
        ..them.value = sampleProfile()
        ..look = sampleLook
        ..between.value = sampleBetween;
      fakes.friends.people.value = const [sara];
    });

    testWidgets('a friend: wins against each other, and an invite', (
      tester,
    ) async {
      await start(tester, '/u/sara');
      expect(find.text('You vs Sara'), findsOne);
      expect(find.bySemanticsLabel('You won 4, Sara won 3'), findsOne);
      expect(find.text('Level 25'), findsOne);
      expect(find.text('DICE'), findsOne);
      expect(find.text('Last played Dec 18, 2026'), findsOne);
      expect(tile('740', 'Ranked'), findsOne);
      await tester.tap(find.text('Invite to a game'));
      await tester.pumpAndSettle();
      expect(find.byType(GameSheet), findsOne);
    });

    testWidgets('a stranger can be asked', (tester) async {
      fakes.friends.people.value = const [];
      fakes.profile.them.value = sampleProfile(relation: Relation.none);
      await start(tester, '/u/sara');
      expect(find.text('Invite to a game'), findsNothing);
      await tester.tap(find.text('Add friend'));
      await tester.pumpAndSettle();
      expect(find.text('Friend request sent'), findsOne);
    });

    testWidgets('nobody has this id', (tester) async {
      fakes.profile.them
        ..value = null
        ..answer = const Ok(null);
      await start(tester, '/u/nobody');
      expect(find.text('Player not found'), findsOne);
    });

    testWidgets('your own id shows your own', (tester) async {
      await start(tester, '/u/ali');
      expect(find.text('Your profile'), findsOne);
    });

    testWidgets('a report needs a reason', (tester) async {
      await start(tester, '/u/sara');
      await press(tester, find.text('Mute, block or report'));
      await press(tester, find.text('Report Sara'));
      await press(tester, find.text('Send report'));
      expect(fakes.profile.done, isEmpty);
      await press(tester, find.text('Cheating'));
      await tester.enterText(find.byType(EditableText), ' odd dice ');
      await press(tester, find.text('Send report'));
      expect(fakes.profile.done, ['report sara cheating odd dice']);
      expect(find.text("Thanks. We'll look into it."), findsOne);
    });

    testWidgets('a guest sees neither', (tester) async {
      final old = fakes;
      fakes = FakeServices(account: guest)
        ..profile.them.value = sampleProfile()
        ..profile.theirStanding.value = old.profile.theirStanding.value;
      await start(tester, '/u/sara');
      await press(tester, find.text('Mute, block or report'));
      expect(find.text('Mute Sara'), findsOne);
      expect(find.text('Report Sara'), findsNothing);
      expect(find.text('Add friend'), findsNothing);
    });

    testWidgets('a tap on a friend opens it', (tester) async {
      final app = await start(tester, '/friends');
      await press(tester, find.text('Sara'));
      expect(app.path.last, '/u/sara');
    });

    testWidgets('a trophy opens its tournament', (tester) async {
      final app = await start(tester, '/u/sara');
      await press(tester, find.text('Winter cup'));
      expect(app.path.last, startsWith('/t/0b5c2f0e'));
      // It is gone: no code to talk about.
      expect(
        find.textContaining("This tournament doesn't exist any more"),
        findsOne,
      );
    });
  });

  for (final locale in const [Locale('en'), Locale('ur')]) {
    testWidgets('everything fits at 200% in $locale', (tester) async {
      Look.small.wear(tester, fakes);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      fakes.profile
        ..look = sampleLook
        ..between.value = sampleBetween;
      final app = await pumpApp(tester, fakes, locale: locale);
      for (final path in ['/profile', '/u/sara']) {
        await app.open(path);
        await tester.pumpAndSettle();
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -4000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
