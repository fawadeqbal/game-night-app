import 'package:flutter/services.dart';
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

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.profile.canWatch.value = true;
  });

  Future<TestApp> open(
    WidgetTester tester, {
    String location = '/settings',
    Size? size,
    Locale locale = const Locale('en'),
    Look? look,
  }) async {
    size == null ? usePhone(tester) : usePhone(tester, size);
    look?.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    await app.open(location);
    return app;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder choice(String label, String option) => find.descendant(
    of: find.byWidgetPredicate((w) => w is ChoiceField && w.label == label),
    matching: find.text(option),
  );

  // Everything the web made less than 48 px high is 48 here, which moves what
  // is under it.
  group('looks like the web', () {
    // The small web shots were scrolled down a little.
    for (final look in {...Look.values}..remove(Look.small)) {
      testWidgets('settings (${look.name})', (tester) async {
        fakes.settings.values['sound'] = 'off';
        await open(tester, look: look);
        // The web has no logo colour, which moves what is under it.
        await look.checkOwn('settings');
      });

      testWidgets('fair dice (${look.name})', (tester) async {
        fakes.history.fairness = const Ok(
          DiceFairness(
            everyone: [170, 165, 181, 160, 172, 168],
            mine: [10, 12, 9, 11, 13, 8],
            days: 30,
          ),
        );
        await open(tester, location: '/fair', look: look);
        await look.check(tester, 'home/fair-dice', within: .2);
      });
    }
  });

  testWidgets('every choice shows at once and is kept', (tester) async {
    await open(tester);
    await tap(tester, choice('Light or dark', 'Dark'));
    expect(
      Theme.of(tester.element(find.text('Account'))).brightness,
      Brightness.dark,
    );
    await tap(tester, choice('Sound', 'Off'));
    await tap(tester, choice('Sound pack', 'Quiet'));
    await tap(tester, choice('Vibration', 'Off'));
    await tap(tester, choice('Tap sound', 'On'));
    await tap(tester, choice('Friends can watch my games', 'Off'));
    expect(fakes.settings.values, {
      'mode': 'dark',
      'sound': 'off',
      'sound_pack': 'quiet',
      'vibration': 'off',
      'tap_sound': 'on',
    });
    expect(fakes.profile.canWatch.value, isFalse);
  });

  testWidgets('the language changes the whole app, and its direction', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, choice('Language', 'اردو'));
    expect(find.text('ترتیبات'), findsOneWidget);
    final screen = tester.element(find.text('ترتیبات'));
    expect(Directionality.of(screen), TextDirection.rtl);
    await tap(tester, find.text('English'));
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('the app wears the board from the locker', (tester) async {
    fakes.settings.values['board'] = 'royal';
    await open(tester);
    Board worn() => GameColors.of(tester.element(find.text('Account'))).board;
    expect(worn(), Board.royal);
    fakes.progress.kept.value = sampleProgress().copyWith(
      equipped: {'theme': 'arcade'},
    );
    await tester.pumpAndSettle();
    expect(worn(), Board.arcade);
    expect(fakes.settings.values['board'], 'arcade');
  });

  testWidgets('the logo takes the colour the player picks', (tester) async {
    final app = await open(tester);
    LogoColor worn() => WornLogo.of(tester.element(find.text('Account')));
    expect(worn(), LogoColor.red);

    await tap(tester, find.text('Blue'));
    expect(worn(), LogoColor.blue);
    expect(fakes.settings.values['logo_color'], 'blue');
    await app.open('/');
    expect(WornLogo.of(tester.element(find.byType(GameLogo))), LogoColor.blue);

    // The game's own colour is what nobody has to keep.
    await app.open('/settings');
    await tap(tester, find.text('Red'));
    expect(worn(), LogoColor.red);
    expect(fakes.settings.values, isNot(contains('logo_color')));
  });

  testWidgets('a kept logo colour is there from the start', (tester) async {
    fakes.settings.values['logo_color'] = 'pink';
    await open(tester);
    expect(WornLogo.of(tester.element(find.text('Account'))), LogoColor.pink);
  });

  testWidgets('no buzz once vibration is off', (tester) async {
    final buzzes = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') buzzes.add(call.arguments);
        return null;
      },
    );
    await open(tester);
    await tap(tester, choice('Vibration', 'Off'));
    expect(buzzes, isEmpty);
    await tap(tester, choice('Vibration', 'On'));
    expect(buzzes, hasLength(1));
  });

  testWidgets('a new name is saved and shown', (tester) async {
    await open(tester);
    await tap(tester, find.text('Change your name'));
    await tester.enterText(find.byType(TextField), '  ');
    await tap(tester, find.text('Save name'));
    expect(find.byType(Notice), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Ali K');
    await tap(tester, find.text('Save name'));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Name saved. New rooms will use it.'), findsOneWidget);
    expect(fakes.auth.current?.name, 'Ali K');
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a saved player signs out at once', (tester) async {
    await open(tester);
    await tap(tester, find.text('Sign out'));
    expect(fakes.auth.current, isNull);
  });

  testWidgets('a guest is told what signing out loses', (tester) async {
    fakes = FakeServices(account: guest);
    fakes.progress.kept.value = sampleProgress(coins: 1500, level: 3);
    await open(tester);
    expect(find.text('Watching'), findsNothing);
    await tap(tester, find.text('Sign out'));
    expect(find.textContaining('1,500 coins, level 3'), findsOneWidget);
    expect(fakes.auth.current, isNotNull);
    await tap(tester, find.text('Sign out and lose it'));
    expect(fakes.auth.current, isNull);
  });

  testWidgets('fair dice asks for a game and a period, and tries again', (
    tester,
  ) async {
    await open(tester, location: '/fair');
    await tap(tester, find.text('Try again'));
    fakes.history.fairness = const Ok(
      DiceFairness(
        everyone: [1, 0, 2, 0, 1, 0],
        mine: [0, 0, 0, 0, 0, 0],
        days: 7,
      ),
    );
    await tap(tester, find.text('Carrom'));
    await tap(tester, find.text('7 days'));
    expect(fakes.history.asked, [
      (null, 30),
      (null, 30),
      (GameKind.carrom, 30),
      (GameKind.carrom, 7),
    ]);
    expect(find.textContaining('Not enough rolls yet'), findsOneWidget);
    expect(find.text('No online rolls here yet.'), findsOneWidget);
    expect(find.text('4 dice'), findsOneWidget);
  });

  for (final language in ['en', 'ur']) {
    for (final location in ['/settings', '/fair']) {
      testWidgets('$location fits a small phone with large text ($language)', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        fakes.history.fairness = const Ok(
          DiceFairness(
            everyone: [170, 165, 181, 160, 172, 168],
            mine: [10, 12, 9, 11, 13, 8],
            days: 30,
          ),
        );
        await open(
          tester,
          location: location,
          size: const Size(320, 568),
          locale: Locale(language),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('graphics follow the phone until the player chooses', (
    tester,
  ) async {
    fakes.settings.values['graphics_slow'] = 'yes';
    await open(tester);
    bool isLight() =>
        Graphics.isLightOf(tester.element(find.byType(GamePage).last));
    expect(isLight(), isTrue);
    expect(find.textContaining('Smooth is on now'), findsOneWidget);

    await tap(tester, choice('Graphics', 'Full detail'));
    expect(isLight(), isFalse);
    expect(fakes.settings.values['graphics'], 'full');

    await tap(tester, choice('Graphics', 'Smooth'));
    expect(isLight(), isTrue);

    // Automatic starts over.
    await tap(tester, choice('Graphics', 'Automatic'));
    expect(isLight(), isFalse);
  });

  group('deleting the account', () {
    testWidgets('says what goes, and asks twice', (tester) async {
      await open(tester);
      await tap(tester, find.text('Delete account'));
      expect(find.textContaining('deleted for good'), findsOneWidget);
      await tap(tester, find.text('Delete my account'));
      expect(fakes.auth.calls, isEmpty);
      await tap(tester, find.text('Tap again to delete for good'));
      expect(fakes.auth.calls.single, startsWith('delete '));
      expect(find.text('Delete your account?'), findsNothing);
      expect(find.text('Your account is deleted.'), findsOneWidget);
    });

    testWidgets('a refusal keeps everything and says why', (tester) async {
      await open(tester);
      fakes.auth.failure = RuleFailure.fromMessage(
        'You are still in a tournament.',
      );
      await tap(tester, find.text('Delete account'));
      await tap(tester, find.text('Delete my account'));
      await tap(tester, find.text('Tap again to delete for good'));
      expect(find.text('You are still in a tournament.'), findsOneWidget);
      expect(fakes.auth.current, isNotNull);
    });

    testWidgets('the page on the website is one tap away', (tester) async {
      await open(tester);
      await tap(tester, find.text('Delete account'));
      await tap(tester, find.text('More about this, or ask us to do it'));
      expect(fakes.sharing.done.single, endsWith('/delete-account/'));
    });
  });

  testWidgets('a phone without a browser is told the address', (tester) async {
    fakes.sharing.hasBrowser = false;
    await open(tester);
    await tap(tester, find.text('Privacy policy'));
    expect(find.textContaining('play.fawadiqbal.dev/privacy/'), findsOneWidget);
  });
}
