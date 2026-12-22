import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _newPlayer = Account(id: 'new', isGuest: false);

/// Each shot of the web's sign-in, and how to get there.
final _states = <String, (Account?, Future<void> Function(_Walk))>{
  'email': (null, (_) async {}),
  'email-invalid': (
    null,
    (walk) async {
      await walk.type('not-an-email');
      await walk.tap('Send me a code');
      walk.leaveField();
    },
  ),
  'code': (null, (walk) => walk.askForCode()),
  'code-wrong': (
    null,
    (walk) async {
      await walk.askForCode();
      walk.fakes.auth.failure = const AuthFailure('', AuthProblem.codeRejected);
      walk.fakes.clock.time = walk.fakes.clock.time.add(
        const Duration(seconds: 1),
      );
      await walk.type('000000');
    },
  ),
  'guest-welcome': (
    null,
    (walk) async {
      await walk.tester.ensureVisible(find.text('Play as guest'));
      await walk.tester.pumpAndSettle();
      await walk.tap('Play as guest');
    },
  ),
  'guest-save': (guest, (walk) => walk.tap('Save')),
  'name': (_newPlayer, (_) async {}),
  'name-empty': (
    _newPlayer,
    (walk) async {
      await walk.tap("Let's play");
      walk.leaveField();
    },
  ),
};

final class _Walk {
  _Walk(this.tester, this.fakes);

  final WidgetTester tester;
  final FakeServices fakes;

  Future<void> tap(String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> type(String text) async {
    await tester.enterText(find.byType(EditableText), text);
    await tester.pumpAndSettle();
  }

  Future<void> askForCode() async {
    await type('ali@example.com');
    await tap('Send me a code');
  }

  void leaveField() => FocusManager.instance.primaryFocus?.unfocus();
}

void main() {
  setUpAll(loadFonts);

  for (final MapEntry(key: name, value: (account, steps)) in _states.entries) {
    for (final look in Look.values) {
      // The web leaves the logo out and the bottom empty here. The app doesn't.
      if (name == 'guest-welcome' && look == Look.small) continue;
      testWidgets('$name looks like the web (${look.name})', (tester) async {
        final fakes = FakeServices(account: account);
        fakes.progress.kept.value = sampleProgress();
        look.wear(tester, fakes);
        fakes.online.everyone.value = const Online({
          'guest': Doing(DoingWhat.menu),
        });
        // New players and guests have no other board yet.
        if (account != null || name == 'guest-welcome') {
          fakes.settings.values['board'] = 'classic';
        }
        await pumpApp(tester, fakes);
        await steps(_Walk(tester, fakes));
        await tester.pumpAndSettle();
        // The dice lie another way each time they are shot.
        await look.check(
          tester,
          'auth/$name',
          within: switch (name) {
            // The guest has another number, and the web's first field is ready
            // to type in.
            'guest-welcome' => .1,
            'guest-save' => .07,
            _ => account == null ? .05 : .02,
          },
        );
      });
    }
  }

  for (final language in ['en', 'ur']) {
    testWidgets('fits a small phone with large text ($language)', (
      tester,
    ) async {
      usePhone(tester, const Size(320, 568));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final fakes = FakeServices();
      final app = await pumpApp(tester, fakes, locale: Locale(language));
      await tester.enterText(find.byType(EditableText), 'ali@example.com');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      fakes.auth.account.value = guest;
      await tester.pumpAndSettle();
      await app.open(AppScreen.save.path);
      fakes.auth.account.value = _newPlayer;
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Sana');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    });
  }
}
