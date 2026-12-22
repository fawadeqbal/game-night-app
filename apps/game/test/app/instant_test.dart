import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';

void main() {
  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  group('a change', () {
    late ProviderContainer container;
    late String saved;
    late List<String> asked;
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      container = ProviderContainer(
        overrides: [servicesProvider.overrideWithValue(fakes.services)],
      );
      addTearDown(container.dispose);
      saved = 'old';
      asked = [];
    });

    String shown() => container.read(instantProvider.of('name', saved));
    bool hasToast() => container.read(toastsProvider) != null;

    /// Changes the name to [value], and what the server is waiting to answer.
    (Future<bool>, Completer<Result<void>>) change(String value) {
      final answer = Completer<Result<void>>();
      final done = container.read(instantProvider.notifier).change(
        'name',
        value,
        () async {
          asked.add(value);
          final result = await answer.future;
          if (result.isOk) saved = value;
          return result;
        },
      );
      return (done, answer);
    }

    test('shows at once and stays when it is saved', () async {
      final (done, answer) = change('new');
      expect(shown(), 'new');
      expect(saved, 'old');
      answer.complete(const Ok(null));
      expect(await done, isTrue);
      expect(shown(), 'new');
      expect(container.read(instantProvider), isEmpty);
      expect(hasToast(), isFalse);
    });

    test('goes back when the server says no, and says why', () async {
      final (done, answer) = change('new');
      expect(shown(), 'new');
      answer.complete(const Err(NetworkFailure()));
      expect(await done, isFalse);
      expect(shown(), 'old');
      expect(hasToast(), isTrue);
    });

    test('goes back at once offline, without asking', () async {
      fakes.connectivity.online.value = false;
      final (done, _) = change('new');
      expect(await done, isFalse);
      expect(asked, isEmpty);
      expect(shown(), 'old');
      expect(hasToast(), isTrue);
    });

    test('only the newest of many is shown and saved', () async {
      final (first, firstAnswer) = change('one');
      final (second, _) = change('two');
      final (third, thirdAnswer) = change('three');
      expect(shown(), 'three');
      firstAnswer.complete(const Err(NetworkFailure()));
      await first;
      await second;
      expect(shown(), 'three');
      expect(hasToast(), isFalse);
      thirdAnswer.complete(const Ok(null));
      await third;
      expect(asked, ['one', 'three']);
      expect(shown(), 'three');
    });

    test('is gone with the player', () async {
      final (done, answer) = change('new');
      fakes.auth.account.value = guest;
      await pumpEventQueue();
      expect(shown(), 'old');
      answer.complete(const Ok(null));
      await done;
      expect(container.read(instantProvider), isEmpty);
    });
  });

  testWidgets('something done offline that was refused is explained', (
    tester,
  ) async {
    await pumpApp(tester, fakes);
    fakes.outbox.refuse(
      const RefusedAction('add_friend', RuleFailure('full', 'They are full.')),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ToastCard, 'They are full.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
