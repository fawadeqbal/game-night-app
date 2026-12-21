import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_services.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('English reads left to right', (tester) async {
    final app = await pumpApp(tester, FakeServices(account: ali));
    await app.open('/friends');
    final title = find.text('Friends');
    expect(Directionality.of(tester.element(title)), TextDirection.ltr);
  });

  testWidgets('Urdu reads right to left', (tester) async {
    final app = await pumpApp(
      tester,
      FakeServices(account: ali),
      locale: const Locale('ur'),
    );
    await app.open('/friends');
    final title = find.text('دوست');
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });

  testWidgets('coming back to the app renews what is old', (tester) async {
    final fakes = FakeServices(account: ali);
    await pumpApp(tester, fakes);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(fakes.refreshes, 1);
  });

  test('English and Urdu have the same strings', () {
    Set<String> keys(String lang) => (jsonDecode(
      File('lib/l10n/app_$lang.arb').readAsStringSync(),
    ) as Map<String, Object?>).keys.where((k) => !k.startsWith('@')).toSet();
    expect(keys('ur'), keys('en'));
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode),
      containsAll(['en', 'ur']),
    );
  });
}
