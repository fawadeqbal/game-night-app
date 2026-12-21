import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the app starts in English and shows its name', (tester) async {
    await tester.pumpWidget(const GameNightApp(locale: Locale('en')));
    expect(find.text('Game Night'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Game Night'))),
      TextDirection.ltr,
    );
  });

  testWidgets('Urdu reads right to left', (tester) async {
    await tester.pumpWidget(const GameNightApp(locale: Locale('ur')));
    final title = find.text('گیم نائٹ');
    expect(title, findsOneWidget);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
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
