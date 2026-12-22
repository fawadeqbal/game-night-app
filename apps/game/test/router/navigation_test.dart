import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';

/// The same cases as the web app's `tests/nav_path.mjs`.
void main() {
  Future<TestApp> start(
    WidgetTester tester, [
    List<String> to = const [],
  ]) async {
    final app = await pumpApp(tester, FakeServices(account: ali));
    for (final location in to) {
      await app.open(location);
    }
    return app;
  }

  testWidgets('going back and forth between two screens never piles up', (
    tester,
  ) async {
    final app = await start(tester, [
      '/profile',
      '/shop',
      '/profile',
      '/shop',
      '/profile',
      '/shop',
      '/activities/daily',
      '/shop',
    ]);
    expect(app.path, ['/', '/profile', '/shop']);
    await app.back();
    expect(app.path, ['/', '/profile']);
    await app.back();
    expect(app.path, ['/']);
  });

  testWidgets('home is the first step again', (tester) async {
    final app = await start(tester, ['/profile', '/friends', '/u/abc', '/']);
    expect(app.path, ['/']);
  });

  testWidgets('tabs of one screen are one step', (tester) async {
    final app = await start(tester, [
      '/activities/daily',
      '/activities/weekly',
      '/shop',
      '/activities/daily',
    ]);
    expect(app.path, ['/', '/activities/daily']);
  });

  testWidgets('Back closes a sheet first', (tester) async {
    final app = await start(tester, ['/play']);
    unawaited(
      showModalBottomSheet<void>(
        context: tester.element(find.byType(GamePage)),
        builder: (_) => const Text('A sheet'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A sheet'), findsOneWidget);
    await app.back();
    expect(find.text('A sheet'), findsNothing);
    expect(app.path, ['/', '/play']);
  });

  testWidgets('a screen opened from a sheet closes the sheet', (tester) async {
    final app = await start(tester, ['/play']);
    unawaited(
      showModalBottomSheet<void>(
        context: tester.element(find.byType(GamePage)),
        builder: (_) => const Text('A sheet'),
      ),
    );
    await tester.pumpAndSettle();
    await app.open('/join/ABC');
    expect(find.text('A sheet'), findsNothing);
    expect(app.path, ['/', '/play', '/join/ABC']);
    await app.back();
    expect(app.path, ['/', '/play']);
  });

  testWidgets('a step that turned out to be a screen on the path goes back to '
      'it', (tester) async {
    final app = await start(tester, ['/rooms', '/room/AAA', '/join/AAA']);
    app.navigation.replace('/room/AAA');
    await tester.pumpAndSettle();
    expect(app.path, ['/', '/rooms', '/room/AAA']);
  });

  testWidgets('a step that turned out to be a new screen is swapped for it', (
    tester,
  ) async {
    final app = await start(tester, ['/tournaments', '/watch/1']);
    app.navigation.replace('/room/BBB');
    await tester.pumpAndSettle();
    expect(app.path, ['/', '/tournaments', '/room/BBB']);
    await app.back();
    expect(app.path, ['/', '/tournaments']);
  });

  testWidgets('a screen opened by a link has home under it', (tester) async {
    final app = await start(tester);
    await app.link('/u/abc');
    expect(app.path, ['/', '/u/abc']);
    await app.back();
    expect(app.path, ['/']);
  });

  testWidgets('the arrow does what Back does', (tester) async {
    final app = await start(tester, ['/profile', '/friends', '/u/x', '/u/y']);
    Future<void> arrow() async {
      await tester.tap(find.byType(BackArrow));
      await tester.pumpAndSettle();
    }

    await arrow();
    expect(app.path.last, '/u/x');
    await arrow();
    expect(app.path.last, '/friends');
    await app.open('/u/y');
    await app.open('/profile');
    expect(app.path, ['/', '/profile']);
  });
}
