import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';

const _newPlayer = Account(id: 'new', isGuest: false);

/// Each shot of the web's sign-in, and how to get there.
final _states = <String, (Account?, Future<void> Function(_Walk))>{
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
    for (final (folder, size) in const [
      ('base', Size(390, 844)),
      ('small', Size(375, 667)),
      ('large', Size(412, 915)),
    ]) {
      testWidgets('$name looks like the web ($folder)', (tester) async {
        usePhone(tester, size);
        final fakes = FakeServices(account: account);
        await pumpApp(tester, fakes);
        await steps(_Walk(tester, fakes));
        await tester.pumpAndSettle();
        final diff = await screenAgainstWeb(tester, '$folder/auth/$name.png');
        // The dice lie another way each time they are shot.
        expect(
          diff.over,
          lessThan(account == null ? .05 : .02),
          reason: '$diff',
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
