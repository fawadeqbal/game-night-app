import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/notice_samples.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.notifications.lines.value = [
      friendAsked,
      rewardWaits,
      matchReady,
      announcement,
    ];
  });

  Future<TestApp> start(
    WidgetTester tester, {
    String at = '/notifications',
    Locale locale = const Locale('en'),
  }) async {
    final app = await pumpApp(tester, fakes, locale: locale);
    await app.open(at);
    return app;
  }

  AppNotification kept(AppNotification line) =>
      fakes.notifications.lines.value.firstWhere((l) => l.id == line.id);

  testWidgets('what happened, by day', (tester) async {
    await start(tester);
    expect(find.text('Today'), findsOne);
    expect(find.text('Zara sent you a friend request'), findsOne);
    expect(find.text('4 min ago'), findsOne);
    expect(find.text('Level 8 reward is waiting'), findsOne);
    expect(find.text('1,500 coins + 2 gems'), findsOne);
    expect(find.text('3 h ago'), findsOne);
    expect(find.text('Yesterday'), findsOne);
    expect(find.text('Friday Cup against Hina'), findsOne);
    expect(find.textContaining('4:00'), findsOne);
    expect(find.text('Earlier'), findsOne);
    // What the app has no words for keeps the server's.
    expect(find.text('The server on announcement'), findsOne);
    expect(find.text('Dec 13'), findsOne);
  });

  testWidgets('in Urdu too', (tester) async {
    await start(tester, locale: const Locale('ur'));
    expect(find.text('Zara نے دوستی کی درخواست بھیجی'), findsOne);
  });

  testWidgets('one at a time, by what they are about', (tester) async {
    await start(tester, at: '/notifications/rewards');
    expect(find.text('Level 8 reward is waiting'), findsOne);
    expect(find.text('Zara sent you a friend request'), findsNothing);
    await tester.tap(find.text('Friends'));
    await tester.pumpAndSettle();
    expect(find.text('Level 8 reward is waiting'), findsNothing);
    expect(find.text('Zara sent you a friend request'), findsOne);
  });

  testWidgets('a line leads to its screen, and is read then', (tester) async {
    final app = await start(tester);
    await tester.tap(find.text('Zara sent you a friend request'));
    await tester.pumpAndSettle();
    expect(app.path.last, '/friends');
    expect(kept(friendAsked).read, isTrue);
    expect(fakes.notifications.pathsRead, ['/friends']);
  });

  testWidgets('one with nowhere to go stays', (tester) async {
    final app = await start(tester);
    final line = find.text('The server on announcement');
    await tester.ensureVisible(line);
    await tester.pumpAndSettle();
    await tester.tap(line);
    await tester.pumpAndSettle();
    expect(app.path.last, '/notifications');
  });

  testWidgets('a swipe marks one unread again', (tester) async {
    await start(tester);
    await tester.drag(
      find.text('Friday Cup against Hina'),
      const Offset(700, 0),
    );
    await tester.pumpAndSettle();
    expect(kept(matchReady).read, isFalse);
  });

  testWidgets('one that was deleted can come back', (tester) async {
    await start(tester);
    final line = find.text('Zara sent you a friend request');
    await tester.drag(line, const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(line, findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(line, findsOne);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('all read, and the read ones cleared', (tester) async {
    await start(tester);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(kept(rewardWaits).read, isTrue);
    await tester.tap(find.text('Clear read'));
    await tester.pumpAndSettle();
    expect(find.textContaining("You're all caught up"), findsOne);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byType(NoticeRow), findsNWidgets(4));
  });

  testWidgets('nothing read to clear', (tester) async {
    fakes.notifications.lines.value = [friendAsked];
    await start(tester);
    await tester.tap(find.text('Clear read'));
    await tester.pump();
    expect(find.text('Nothing read to clear'), findsOne);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
