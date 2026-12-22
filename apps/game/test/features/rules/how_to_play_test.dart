import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';

void main() {
  final fakes = FakeServices(account: ali);

  List<String> titles(GameRules rules, String language) => [
    for (final step in playGames[rules.game]!.howTo(
      rules,
      lookupAppLocalizations(Locale(language)),
    ))
      step.title,
  ];

  test('every game explains itself in both languages', () {
    for (final game in playGames.keys) {
      final rules = RuleChoices.startOf(game);
      final english = titles(rules, 'en');
      final urdu = titles(rules, 'ur');
      expect(english, hasLength(greaterThan(3)), reason: game.name);
      expect(urdu, hasLength(english.length), reason: game.name);
      for (final (at, title) in urdu.indexed) {
        expect(title, isNot(english[at]));
      }
    }
  });

  test('double six says what this room plays', () {
    expect(titles(const GameRules.doubleSix(rerolls: 1), 'en'), [
      'Roll both dice',
      'A double six rolls again',
      'Three in a row is too many',
      'Set the target',
      'Then chase it',
      'A tie? Super over',
      '15 seconds for each roll',
      "Didn't like that roll?",
    ]);
    final plain = titles(const GameRules.doubleSix(dice: 1, timer: 0), 'en');
    expect(plain.first, 'Roll your die');
    expect(plain.last, 'A tie? Super over');
  });

  test('snakes says what this room plays', () {
    expect(titles(const GameRules.snakes(), 'en'), [
      'Race to square 100',
      'Up the ladders',
      'Down the snakes',
      'A six rolls again',
      'Land exactly on 100',
      'Then race for 2nd',
      '15 seconds for each roll',
    ]);
    const plain = GameRules.snakes(
      exact: false,
      sixRollsAgain: false,
      timer: 0,
    );
    expect(titles(plain, 'en').skip(3), [
      'Any roll finishes',
      'Then race for 2nd',
    ]);
  });

  testWidgets('from the menu, signed out and offline', (tester) async {
    final app = await pumpApp(tester, FakeServices());
    await app.open('/rules');
    expect(find.text('How to play'), findsOneWidget);
    // One of the games to pick from, and the name over its rules.
    expect(find.text('Double six dice'), findsNWidgets(2));
    expect(find.byType(RuleStep), findsNWidgets(8));
    await tester.tap(find.text('Snakes and ladders'));
    await tester.pumpAndSettle();
    expect(find.text('Down the snakes'), findsOneWidget);
  });

  testWidgets('before a game starts, with the rules picked', (tester) async {
    final app = await pumpApp(tester, fakes);
    await app.open('/offline/double_six');
    await tester.tap(find.bySemanticsLabel('How to play'));
    await tester.pumpAndSettle();
    expect(find.byType(RuleStep), findsNWidgets(6));
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(RuleStep), findsNothing);
  });

  testWidgets('fits with text twice as big', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await pumpApp(tester, fakes);
    await app.open('/rules');
    expect(tester.takeException(), isNull);
  });
}
