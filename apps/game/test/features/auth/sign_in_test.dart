import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices());

  Future<TestApp> open(WidgetTester tester) {
    usePhone(tester);
    return pumpApp(tester, fakes);
  }

  Future<void> askForCode(WidgetTester tester) async {
    await tester.enterText(find.byType(EditableText), ' Ali@Example.com ');
    await tester.tap(find.text('Send me a code'));
    await tester.pumpAndSettle();
  }

  testWidgets('signs in with an emailed code, checked on the last digit', (
    tester,
  ) async {
    final app = await open(tester);
    await askForCode(tester);
    expect(find.text('Check your email'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(fakes.auth.calls, [
      'code ali@example.com',
      'verify ali@example.com 123456',
    ]);
    expect(app.path, [AppScreen.home.path]);
    expect(fakes.settings.values.keys, ['last_email']);
  });

  testWidgets('a wrong code says so and empties the box', (tester) async {
    await open(tester);
    await askForCode(tester);
    fakes.auth.failure = const AuthFailure('', AuthProblem.codeRejected);
    await tester.enterText(find.byType(EditableText), '111111');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('That code is wrong'), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      '',
    );
  });

  testWidgets('pastes the code from the email', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? {'text': 'Your code is 654 321'}
          : null,
    );
    await open(tester);
    await askForCode(tester);
    await tester.tap(find.text('Paste code'));
    await tester.pumpAndSettle();
    expect(fakes.auth.calls.last, 'verify ali@example.com 654321');
  });

  testWidgets('a new code can be asked for after a minute', (tester) async {
    await open(tester);
    await askForCode(tester);
    expect(find.text('New code in 60s'), findsOneWidget);
    fakes.clock.advance(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Send a new code'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('A new code is on its way.'), findsOneWidget);
    expect(find.text('New code in 60s'), findsOneWidget);
  });

  testWidgets('the code box is still there after the phone closed the app', (
    tester,
  ) async {
    await open(tester);
    await askForCode(tester);
    final again = FakeServices()..settings.values.addAll(fakes.settings.values);
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, again);
    expect(find.text('Check your email'), findsOneWidget);
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('ali@example.com'), findsOneWidget);
  });

  testWidgets('says why it did not work', (tester) async {
    await open(tester);
    await tester.tap(find.text('Send me a code'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    fakes.connectivity.online.value = false;
    await askForCode(tester);
    expect(find.textContaining('Connect to the internet'), findsOneWidget);
    expect(fakes.auth.calls, isEmpty);
    fakes.connectivity.online.value = true;
    fakes.auth.failure = const NetworkFailure();
    await askForCode(tester);
    expect(find.textContaining('Could not reach the server'), findsOneWidget);
  });

  testWidgets('a guest starts with one tap', (tester) async {
    final app = await open(tester);
    await tester.tap(find.text('Play as guest'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Starting…'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(app.path, [AppScreen.home.path]);
    expect(find.byType(ToastCard), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.byType(ToastCard), findsNothing);
  });

  testWidgets('offline games need no account', (tester) async {
    final app = await open(tester);
    await tester.tap(find.text('Play offline'));
    await tester.pumpAndSettle();
    expect(app.path.last, startsWith('/offline'));
    await app.back();
    expect(find.text('Welcome'), findsOneWidget);
  });

  testWidgets('a friend with a link is told what it is for', (tester) async {
    final app = await open(tester);
    await app.link('/join/ABC234');
    expect(find.text('Join the game'), findsOneWidget);
    await tester.tap(find.text('Play as guest'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/join/ABC234');
    await tester.pump(const Duration(seconds: 6));
  });

  // The height that stays when the phone's bars, the browser's and the
  // keyboard have theirs.
  for (final (name, size, typing) in const [
    ('an iPhone', Size(390, 844), 336.0),
    ('an iPhone in its browser', Size(390, 709), 290.0),
    ('a small iPhone', Size(375, 667), 260.0),
    ('a small iPhone in its browser', Size(375, 553), 200.0),
    ('a small Android phone in its browser', Size(360, 560), 240.0),
  ]) {
    for (final language in ['en', 'ur']) {
      testWidgets('all of it fits $name ($language)', (tester) async {
        usePhone(tester, size);
        await pumpApp(tester, fakes, locale: Locale(language));
        double hidden() => tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .maxScrollExtent;
        expect(hidden(), 0);
        await tester.enterText(find.byType(EditableText), 'ali@example.com');
        await tester.testTextInput.receiveAction(TextInputAction.send);
        await tester.pumpAndSettle();
        expect(find.byType(CodeField), findsOneWidget);
        expect(hidden(), 0);
        tester.view.viewInsets = FakeViewPadding(
          bottom: typing * tester.view.devicePixelRatio,
        );
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        // Only the note under the buttons may be out of sight.
        for (final button in [
          find.byType(CodeField),
          find.byType(ButtonPair),
        ]) {
          final box = tester.getRect(button);
          expect(box.top, greaterThanOrEqualTo(0));
          expect(box.bottom, lessThanOrEqualTo(size.height - typing));
        }
      });
    }
  }
}
