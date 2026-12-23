import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.alertPhone.access = AlertAccess.askable;
  });

  Future<TestApp> start(
    WidgetTester tester,
    String at, {
    Locale locale = const Locale('en'),
  }) async {
    final app = await pumpApp(tester, fakes, locale: locale);
    await app.open(at);
    return app;
  }

  Finder setting([String? option]) {
    final field = find.byWidgetPredicate(
      (widget) => widget is ChoiceField && widget.label == 'Notifications',
    );
    return option == null
        ? field
        : find.descendant(of: field, matching: find.text(option));
  }

  bool? isOn(WidgetTester tester) =>
      tester.widget<ChoiceField<bool>>(setting()).value;

  Future<void> choose(WidgetTester tester, String option) async {
    await Scrollable.ensureVisible(tester.element(setting()), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(setting(option));
    await tester.pumpAndSettle();
  }

  group('in Settings', () {
    testWidgets('go on after a yes, and off again', (tester) async {
      await start(tester, '/settings');
      expect(isOn(tester), isFalse);
      expect(fakes.alertPhone.asked, 0, reason: 'only a tap asks');

      await choose(tester, 'On');
      expect(isOn(tester), isTrue);
      expect(fakes.alerts.told, ['save']);
      expect(fakes.settings.values['alerts_for'], ali.id);

      await choose(tester, 'Off');
      expect(isOn(tester), isFalse);
      expect(fakes.alerts.told, ['save', 'remove']);
      expect(fakes.alertPhone.held, isNull);
    });

    testWidgets('stay off after a no, and say what to do', (tester) async {
      fakes.alertPhone.answer = AlertAccess.blocked;
      await start(tester, '/settings');
      await choose(tester, 'On');
      expect(isOn(tester), isFalse);
      expect(find.textContaining('are blocked for Game Night'), findsWidgets);
      expect(fakes.alerts.told, isEmpty);
    });

    testWidgets('stay off when the server never heard', (tester) async {
      fakes.alerts.failure = const NetworkFailure();
      await start(tester, '/settings');
      await choose(tester, 'On');
      expect(isOn(tester), isFalse);
    });

    testWidgets('need the Home Screen on an iPhone', (tester) async {
      fakes.alertPhone.access = AlertAccess.needsInstall;
      await start(tester, '/settings');
      await choose(tester, 'On');
      expect(find.text('Get notifications on your iPhone'), findsOne);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(isOn(tester), isFalse);
    });

    testWidgets('are not there where the phone has none', (tester) async {
      fakes.alertPhone.access = AlertAccess.missing;
      await start(tester, '/settings');
      expect(setting(), findsNothing);
    });
  });

  group('signing out', () {
    test('takes this phone off the list and stops it here', () async {
      await fakes.alertPhone.turnOn();
      await stopAlerts(fakes.alertPhone, fakes.alerts);
      expect(fakes.alerts.told, ['remove']);
      expect(fakes.alertPhone.held, isNull);
      await stopAlerts(fakes.alertPhone, fakes.alerts);
      expect(fakes.alerts.told, ['remove'], reason: 'nothing left to take');
    });

    testWidgets('does not wait for a server that is silent', (tester) async {
      await fakes.alertPhone.turnOn();
      var isDone = false;
      stopAlerts(
        fakes.alertPhone,
        _SilentAlerts(),
      ).then((_) => isDone = true).ignore();
      await tester.pump(const Duration(seconds: 3));
      expect(isDone, isTrue);
      expect(fakes.alertPhone.held, isNull);
    });

    testWidgets('elsewhere stops it here too', (tester) async {
      await start(tester, '/settings');
      await choose(tester, 'On');
      fakes.auth.account.value = null;
      await tester.pumpAndSettle();
      expect(fakes.alertPhone.held, isNull);
    });

    testWidgets('the same player has them back, the next one does not', (
      tester,
    ) async {
      fakes.alertPhone.access = AlertAccess.allowed;
      fakes.settings.values['alerts_for'] = ali.id;
      fakes.auth.account.value = null;
      await pumpApp(tester, fakes);
      expect(fakes.alerts.told, isEmpty);
      fakes.auth.account.value = ali.copyWith(id: 'omar');
      await tester.pumpAndSettle();
      expect(fakes.alerts.told, isEmpty);
      fakes.auth.account.value = ali;
      await tester.pumpAndSettle();
      expect(fakes.alerts.told, ['save']);
    });
  });

  group('the inbox', () {
    testWidgets('offers them until they are on', (tester) async {
      await start(tester, '/notifications');
      expect(find.text('Never miss your turn'), findsOne);
      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();
      expect(fakes.alerts.told, ['save']);
      expect(find.text('Never miss your turn'), findsNothing);
    });

    testWidgets('says when the phone could not set them up', (tester) async {
      final google = Completer<void>();
      fakes.alertPhone
        ..wait = google.future
        ..failure = const UnexpectedFailure('SERVICE_NOT_AVAILABLE');
      await start(tester, '/notifications');
      await tester.tap(find.text('Turn on'));
      await tester.pump();
      expect(find.text('Turning on…'), findsOne);

      google.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining('could not set up'), findsOne);
      expect(find.textContaining('SERVICE_NOT_AVAILABLE'), findsOne);
      expect(find.text('Turn on'), findsOne);
      expect(fakes.alerts.told, isEmpty);

      fakes.alertPhone.failure = null;
      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();
      expect(fakes.alerts.told, ['save']);
    });

    testWidgets('leaves it when hidden, in Urdu too', (tester) async {
      await start(tester, '/notifications', locale: const Locale('ur'));
      expect(find.byType(NewsCard), findsOne);
      tester.widget<NewsCard>(find.byType(NewsCard)).onHide();
      await tester.pumpAndSettle();
      expect(find.byType(NewsCard), findsNothing);
    });
  });

  testWidgets('one that is tapped opens its place', (tester) async {
    final app = await start(tester, '/settings');
    fakes.alertPhone.tapped.value = '#/friends';
    await tester.pumpAndSettle();
    expect(app.path.last, '/friends');
  });
}

final class _SilentAlerts implements AlertsRepository {
  @override
  Future<Result<void>> save(AlertAddress address) => _never();
  @override
  Future<Result<void>> remove(AlertAddress address) => _never();

  Future<Result<void>> _never() => Completer<Result<void>>().future;
}
