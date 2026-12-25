import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:image/image.dart' as img;

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  final picture = img.encodeJpg(
    img.Image(width: 40, height: 80)..clear(img.ColorRgb8(20, 90, 160)),
  );
  final asked = SupportMessage(
    id: 1,
    isMine: true,
    at: DateTime(2026, 12, 22, 11, 40),
    body: 'I won but got no coins',
  );
  final answered = SupportMessage(
    id: 2,
    isMine: false,
    at: DateTime(2026, 12, 22, 11, 55),
    body: 'Which game was it?',
  );

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.photos.picture = picture;
    fakes.support
      ..image = picture
      ..threads[1001] = SupportThread(sampleTicket(), [asked, answered]);
  });

  Future<TestApp> start(
    WidgetTester tester, {
    String at = '/support/1001',
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
  }) async {
    usePhone(tester, size);
    final app = await pumpApp(tester, fakes, locale: locale);
    await app.open(at);
    return app;
  }

  Future<void> write(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(GameField), text);
    await tester.tap(find.text('Send'));
    await tester.pump();
  }

  String typed(WidgetTester tester) =>
      tester.widget<GameField>(find.byType(GameField)).controller.text;

  group('the list', () {
    testWidgets('has nothing at first', (tester) async {
      await start(tester, at: '/support');
      expect(find.textContaining('No tickets yet'), findsOne);
    });

    testWidgets('says how far each is, and opens it', (tester) async {
      fakes.support.kept.answer = Ok([
        sampleTicket(isUnread: true, stage: SupportStage.waiting),
        sampleTicket(id: 1000, subject: 'Name', stage: SupportStage.closed),
      ]);
      final app = await start(tester, at: '/support');
      expect(find.text('New answer'), findsOne);
      expect(find.text('Closed'), findsOne);
      expect(find.text('Coins and items · 5 min ago'), findsNWidgets(2));
      await tester.tap(find.text('Coins missing after a game'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/support/1001');
      expect(find.text('Which game was it?'), findsOne);
    });

    testWidgets('hears of an answer by itself', (tester) async {
      await start(tester, at: '/support');
      fakes.support.kept.answer = Ok([sampleTicket(isUnread: true)]);
      fakes.support.arrives(1001, answered);
      await tester.pumpAndSettle();
      expect(find.text('New answer'), findsOne);
    });
  });

  group('a new ticket', () {
    Future<void> fill(WidgetTester tester) async {
      await tester.tap(find.text('New ticket'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Something is broken'));
      final fields = find.byType(GameField);
      await tester.enterText(fields.first, 'The board is black');
      await tester.enterText(fields.last, 'After an update');
      await tester.pumpAndSettle();
    }

    testWidgets('goes out once, and opens', (tester) async {
      final app = await start(tester, at: '/support');
      await fill(tester);
      final add = find.text('Add a picture');
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.byType(PictureThumb), findsOne);
      final send = find.text('Send to support');

      fakes.support.failure = const NetworkFailure();
      await tester.ensureVisible(send);
      await tester.pumpAndSettle();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.byType(Notice), findsOne);
      await tester.ensureVisible(send);
      await tester.pumpAndSettle();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(
        fakes.support.asked.last,
        startsWith('open bug: The board is black: After an update [ali/'),
      );
      expect(app.path, ['/', '/support', '/support/1002']);
      expect(find.text('After an update'), findsOne);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('needs all three', (tester) async {
      await start(tester, at: '/support');
      await tester.tap(find.text('New ticket'));
      await tester.pumpAndSettle();
      final send = find.widgetWithText(GameButton, 'Send to support');
      expect(tester.widget<GameButton>(send).onPressed, isNull);
    });

    testWidgets('a guest writes without pictures', (tester) async {
      fakes = FakeServices(account: guest);
      await start(tester, at: '/support');
      await fill(tester);
      expect(find.text('Add a picture'), findsNothing);
      expect(find.textContaining('Save your progress'), findsOne);
      final send = find.text('Send to support');
      await tester.ensureVisible(send);
      await tester.pumpAndSettle();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(fakes.support.asked, hasLength(1));
    });
  });

  group('a ticket', () {
    testWidgets('shows an answer the moment it comes', (tester) async {
      await start(tester);
      expect(find.textContaining('Game Night support'), findsOne);
      fakes.support.arrives(
        1001,
        SupportMessage(
          id: 3,
          isMine: false,
          at: DateTime(2026, 12, 22, 11, 59),
          body: 'Your coins are back',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your coins are back'), findsOne);
    });

    testWidgets('shows what is sent at once, and once', (tester) async {
      await start(tester);
      final wait = fakes.support.wait = Completer();
      await write(tester, 'Snakes');
      expect(find.text('Snakes'), findsOne);
      expect(typed(tester), isEmpty);
      expect(
        tester
            .widgetList<ChatLine>(find.byType(ChatLine))
            .where((line) => line.isSending),
        hasLength(1),
      );
      wait.complete();
      await tester.pumpAndSettle();
      expect(find.text('Snakes'), findsOne);
      expect(fakes.support.asked, ['reply 1001: Snakes []']);
    });

    testWidgets('gives the words back when it did not work', (tester) async {
      await start(tester);
      fakes.support.failure = const NetworkFailure();
      await write(tester, 'Snakes');
      await tester.pump(const Duration(milliseconds: 100));
      expect(typed(tester), 'Snakes');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      // The server may have the first one after all.
      expect(fakes.support.requests.toSet(), hasLength(1));
      expect(find.text('Snakes'), findsOne);
    });

    testWidgets('takes pictures along, up to three', (tester) async {
      await start(tester);
      for (var n = 0; n < 4; n++) {
        await tester.tap(find.bySemanticsLabel('Add a picture'));
        await tester.pumpAndSettle();
      }
      expect(find.byType(PictureThumb), findsNWidgets(3));
      expect(find.text('Up to 3 pictures with a message'), findsOne);
      await tester.tap(find.byType(PictureThumb).first);
      await tester.pumpAndSettle();
      expect(find.byType(PictureThumb), findsNWidgets(2));
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(fakes.support.asked.where((a) => a == 'picture'), hasLength(2));
      expect(find.byType(PictureThumb), findsNWidgets(2));
      await tester.tap(find.byType(PictureThumb).first);
      await tester.pumpAndSettle();
      expect(find.byType(GameSheet), findsOne);
    });

    testWidgets('says when the team saw it', (tester) async {
      fakes.support.threads[1001] = SupportThread(
        sampleTicket(seenAt: DateTime(2026, 12, 22, 11, 45)),
        [asked],
      );
      await start(tester);
      expect(find.text('Seen'), findsOne);
      await write(tester, 'Hello?');
      await tester.pumpAndSettle();
      expect(find.text('Seen'), findsNothing);
    });

    testWidgets('solved, it can still be written to', (tester) async {
      await start(tester);
      await tester.tap(find.text("It's solved"));
      await tester.pumpAndSettle();
      expect(find.textContaining('You marked this as solved'), findsOne);
      expect(find.text("It's solved"), findsNothing);
      expect(find.byType(GameField), findsOne);
    });

    testWidgets('closed, it leads to a new one', (tester) async {
      fakes.support.threads[1001] = SupportThread(
        sampleTicket(stage: SupportStage.closed),
        [asked],
      );
      await start(tester);
      expect(find.byType(GameField), findsNothing);
      await tester.tap(find.byType(DockButton));
      await tester.pumpAndSettle();
      expect(find.text('What is it about?'), findsOne);
    });

    testWidgets('that is not there says so', (tester) async {
      await start(tester, at: '/support/7');
      expect(find.textContaining("isn't there"), findsOne);
    });
  });

  testWidgets('a notice of an answer opens its ticket', (tester) async {
    fakes.notifications.lines.value = [
      AppNotification(
        id: 5,
        category: NotificationCategory.news,
        kind: 'support_reply',
        title: 'Support answered you',
        body: 'Which game was it?',
        at: DateTime(2026, 12, 22, 11, 55),
        read: false,
        path: '/support/1001',
      ),
    ];
    final app = await start(
      tester,
      at: '/notifications',
      locale: const Locale('ur'),
    );
    await tester.tap(find.text('سپورٹ نے جواب دیا'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/support/1001');
  });

  for (final language in ['en', 'ur']) {
    for (final at in ['/support', '/support/1001']) {
      testWidgets('$at fits a small phone with large text ($language)', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        fakes.support.kept.answer = Ok([sampleTicket(isUnread: true)]);
        await start(
          tester,
          at: at,
          size: const Size(320, 568),
          locale: Locale(language),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
