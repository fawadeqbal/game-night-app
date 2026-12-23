import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: guest));

  Future<TestApp> openSave(WidgetTester tester) async {
    usePhone(tester);
    final app = await pumpApp(tester, fakes);
    await app.open(AppScreen.save.path);
    return app;
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String name, String email) async {
    await tester.enterText(find.byType(EditableText).first, name);
    await tester.enterText(find.byType(EditableText).last, email);
    await tap(tester, 'Send me a code');
  }

  testWidgets('a guest keeps everything under their email', (tester) async {
    final app = await openSave(tester);
    await fill(tester, 'Ali', 'ali@example.com');
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    // The name was given already, so the last step does itself.
    expect(fakes.auth.calls, [
      'save ali@example.com Ali',
      'keep ali@example.com 123456',
      'name Ali',
    ]);
    expect(find.text('Welcome, Ali!'), findsOneWidget);
    await tap(tester, 'Find friends');
    expect(app.path, [AppScreen.home.path, AppScreen.friends.path]);
    expect(find.text('Welcome, Ali!'), findsNothing);
  });

  testWidgets('a guest name is not a name', (tester) async {
    await openSave(tester);
    await fill(tester, 'Guest 1234', 'ali@example.com');
    expect(
      find.text('Choose your own name, not a guest name.'),
      findsOneWidget,
    );
    expect(fakes.auth.calls, isEmpty);
  });

  testWidgets('losing a guest to an older account takes two taps', (
    tester,
  ) async {
    final app = await openSave(tester);
    fakes.auth.failure = const AuthFailure('', AuthProblem.emailTaken);
    await fill(tester, 'Ali', 'ali@example.com');
    expect(
      find.text('ali@example.com already has a Game Night account.'),
      findsOneWidget,
    );
    await tap(tester, 'Sign in to it');
    expect(fakes.auth.calls, hasLength(1));
    // Too long after the first tap is no second tap.
    await tester.pump(const Duration(seconds: 5));
    await tap(tester, 'Sign in to it');
    await tap(tester, 'Tap again. This guest will be lost');
    expect(fakes.auth.calls.last, 'sign out');
    expect(app.path.last, AppScreen.login.path);
    expect(find.text('ali@example.com'), findsOneWidget);
  });

  testWidgets('a new player is asked for a name', (tester) async {
    usePhone(tester);
    fakes = FakeServices(account: const Account(id: 'new', isGuest: false));
    final app = await pumpApp(tester, fakes);
    expect(app.path.last, AppScreen.name.path);
    await tap(tester, "Let's play");
    expect(find.text('Enter your name.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Sana');
    await tap(tester, "Let's play");
    expect(app.path, [AppScreen.home.path]);
    expect(find.textContaining('Welcome'), findsNothing);
  });
}
