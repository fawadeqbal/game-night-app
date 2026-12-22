import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';

void _go(WidgetTester tester, List<AppLifecycleState> states) =>
    states.forEach(tester.binding.handleAppLifecycleStateChanged);

void _leave(WidgetTester tester) => _go(tester, const [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
]);

void _return(WidgetTester tester) => _go(tester, const [
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
]);

void main() {
  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  group('leaving and coming back', () {
    testWidgets('renews what is old, once', (tester) async {
      await pumpApp(tester, fakes);
      final asked = fakes.ongoing.asked;
      _leave(tester);
      await tester.pump();
      expect(fakes.refreshes, 0);
      _return(tester);
      await tester.pumpAndSettle();
      expect(fakes.refreshes, 1);
      expect(fakes.ongoing.asked, asked + 1);
    });

    testWidgets('a notification shade is not leaving', (tester) async {
      await pumpApp(tester, fakes);
      _go(tester, const [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      await tester.pumpAndSettle();
      expect(fakes.refreshes, 0);
    });

    testWidgets('a quick look elsewhere stays online, a long one does not', (
      tester,
    ) async {
      await pumpApp(tester, fakes);
      expect(fakes.online.listeners, 1);
      _leave(tester);
      await tester.pump(const Duration(seconds: 20));
      expect(fakes.online.listeners, 1);
      _return(tester);
      await tester.pump(const Duration(seconds: 20));
      expect(fakes.online.listeners, 1);

      _leave(tester);
      await tester.pump(const Duration(seconds: 31));
      await tester.pump();
      expect(fakes.online.listeners, 0);
      _return(tester);
      await tester.pumpAndSettle();
      expect(fakes.online.listeners, 1);
    });

    testWidgets('nothing is asked in the background', (tester) async {
      await pumpApp(tester, fakes);
      _leave(tester);
      await tester.pump(const Duration(seconds: 1));
      final asked = fakes.matchmaking.asked;
      expect(asked, greaterThan(0));
      fakes.online.everyone.value = const Online({});
      await tester.pump(const Duration(minutes: 1));
      expect(fakes.matchmaking.asked, asked);
      _return(tester);
      await tester.pumpAndSettle();
      expect(fakes.matchmaking.asked, asked + 1);
    });
  });

  group("the phone's screen stays on", () {
    final navigator = GlobalKey<NavigatorState>();
    Future<void> pump(WidgetTester tester, {bool on = true}) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [servicesProvider.overrideWithValue(fakes.services)],
          child: MaterialApp(
            navigatorKey: navigator,
            home: KeepAwake(on: on, child: const Text('game')),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('while a game is on', (tester) async {
      await pump(tester);
      expect(fakes.isAwake, isTrue);
      await pump(tester, on: false);
      expect(fakes.isAwake, isFalse);
    });

    testWidgets('under a sheet, but not under another screen', (tester) async {
      await pump(tester);
      navigator.currentState!
          .push(
            DialogRoute<void>(
              context: navigator.currentContext!,
              builder: (_) => const Text('sheet'),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();
      expect(fakes.isAwake, isTrue);
      navigator.currentState!.pop();
      navigator.currentState!
          .push(MaterialPageRoute<void>(builder: (_) => const Text('shop')))
          .ignore();
      await tester.pumpAndSettle();
      expect(fakes.isAwake, isFalse);
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(fakes.isAwake, isTrue);
    });

    testWidgets('from one game to the next, and not after', (tester) async {
      await pump(tester);
      navigator.currentState!
          .pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const KeepAwake(child: Text('next')),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();
      expect(fakes.isAwake, isTrue);
      navigator.currentState!
          .pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const Text('home')),
          )
          .ignore();
      await tester.pumpAndSettle();
      expect(fakes.isAwake, isFalse);
    });
  });
}
