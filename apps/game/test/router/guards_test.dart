import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('signed out, a link waits until after signing in', (
    tester,
  ) async {
    final fakes = FakeServices();
    final app = await pumpApp(tester, fakes);
    expect(app.path.last, '/login');
    await app.link('/room/ABC123');
    expect(app.path.last, '/login');
    fakes.auth.account.value = guest;
    await tester.pumpAndSettle();
    expect(app.path, ['/', '/room/ABC123']);
  });

  testWidgets('a new player chooses a name first', (tester) async {
    final fakes = FakeServices(account: ali.copyWith(chosenName: null));
    final app = await pumpApp(tester, fakes);
    expect(app.path.last, '/name');
    await app.link('/friends');
    expect(app.path.last, '/name');
    fakes.auth.account.value = ali;
    await tester.pumpAndSettle();
    expect(app.path, ['/', '/friends']);
  });

  testWidgets('signing out closes everything', (tester) async {
    final fakes = FakeServices(account: ali);
    final app = await pumpApp(tester, fakes);
    await app.open('/profile');
    await app.open('/wallet');
    fakes.auth.account.value = null;
    await tester.pumpAndSettle();
    expect(app.path.last, '/login');
    fakes.auth.account.value = guest;
    await tester.pumpAndSettle();
    expect(app.path, hasLength(lessThan(4)));
  });

  testWidgets('a guest sees what saving brings, and gets there', (
    tester,
  ) async {
    final app = await pumpApp(tester, FakeServices(account: guest));
    await app.open('/ranked');
    expect(find.text('Save your progress to play ranked'), findsOneWidget);
    await tester.ensureVisible(find.text('Create my account'));
    await tester.tap(find.text('Create my account'));
    await tester.pumpAndSettle();
    expect(app.path, ['/', '/ranked', '/save']);
  });

  testWidgets('a feature that is switched off says so, until it is back', (
    tester,
  ) async {
    final fakes = FakeServices(account: ali);
    final app = await pumpApp(tester, fakes);
    fakes.config.kept.value = const AppConfig(off: {'clubs'});
    await app.open('/clubs');
    expect(find.text('Clubs is switched off for now'), findsOneWidget);
    fakes.config.kept.value = const AppConfig();
    await tester.pumpAndSettle();
    expect(find.text('Clubs is switched off for now'), findsNothing);
  });

  group('maintenance', () {
    testWidgets('covers the app and ends by itself', (tester) async {
      final fakes = FakeServices(account: ali);
      final app = await pumpApp(tester, fakes);
      await app.open('/shop');
      fakes.config.kept.value = AppConfig(
        maintenance: Maintenance(
          title: 'New boards coming',
          until: fakes.clock.time.add(const Duration(minutes: 5)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('New boards coming'), findsOneWidget);
      fakes.clock.time = fakes.clock.time.add(const Duration(minutes: 5));
      await tester.pump(const Duration(minutes: 5));
      expect(find.text('New boards coming'), findsNothing);
      expect(app.path, ['/', '/shop']);
    });

    testWidgets('trying again asks the server', (tester) async {
      final fakes = FakeServices(account: ali);
      await pumpApp(tester, fakes);
      const closed = AppConfig(maintenance: Maintenance());
      fakes.config.kept
        ..value = closed
        ..answer = const Ok(closed);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Still working on it. Try again soon.'), findsOneWidget);
      fakes.config.kept.answer = const Ok(AppConfig());
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Back soon'), findsNothing);
      expect(fakes.config.kept.loads, 2);
    });
  });
}
