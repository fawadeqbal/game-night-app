import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/router/app_router.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import 'stack.dart';
import 'web_player.dart';

/// Real time and a real network, unlike every other test.
final class _LiveBinding extends LiveTestWidgetsFlutterBinding {
  @override
  bool get overrideHttpClient => false;
}

/// One room, one game and one result, with the app on one side and the web app
/// on the other, over the production schema. Run by `tool/both_apps_test.sh`.
void main() {
  _LiveBinding();
  setUpAll(loadFonts);

  late WebPlayer web;
  late Services phone;

  Future<AppNavigation> start(WidgetTester tester, String session) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    phone = await LocalStack.phoneOf(session);
    final container = ProviderContainer(
      overrides: [servicesProvider.overrideWithValue(phone)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ScreenShot(child: GameNightApp()),
      ),
    );
    return AppNavigation(container.read(routerProvider));
  }

  Future<void> until(
    WidgetTester tester,
    Finder what, {
    int seconds = 30,
    WebPlayer? from,
  }) async {
    for (var i = 0; i < seconds * 5; i++) {
      if (what.evaluate().isNotEmpty) return;
      if (from?.problem case final problem?) fail('In the web app: $problem');
      await tester.pump(const Duration(milliseconds: 200));
    }
    final words = tester.widgetList<Text>(find.byType(Text));
    fail('Never saw $what, but: ${words.map((t) => t.data).nonNulls.toList()}');
  }

  /// Rolls whenever it can, until there is a result.
  Future<Ending> play(WidgetTester tester, String shot) async {
    final hero = find.byType(ResultHero);
    for (var i = 0; i < 600 && hero.evaluate().isEmpty; i++) {
      final roll = find.byType(RollButton).evaluate().firstOrNull?.widget;
      if (roll is RollButton && roll.onPressed != null) roll.onPressed!();
      await tester.pump(const Duration(milliseconds: 200));
    }
    await until(tester, hero, seconds: 1);
    final result = tester.widget<ResultHero>(hero);
    if (Platform.environment['SHOTS'] case final folder?) {
      await shoot(tester, '$folder/$shot.png');
    }
    return (
      headline: result.headline,
      scores: {for (final p in result.players) p.name: int.parse(p.score)},
    );
  }

  /// Both tell the same story, each from their own side.
  void expectSame(Ending app, Ending web) {
    expect(app.scores, web.scores);
    expect(app.scores.keys, unorderedEquals(['Ali Phone', 'Sara Web']));
    final isMine = app.scores['Ali Phone']! > app.scores['Sara Web']!;
    // A super over settles a tie, so somebody won.
    expect(app.headline, isMine ? 'Victory!' : 'Defeat');
    expect(web.headline, isMine ? 'Defeat' : 'Victory!');
  }

  testWidgets('a friend in the web app joins a room from this app', (
    tester,
  ) async {
    final (ali, sara) = await (
      LocalStack.join('Ali Phone'),
      LocalStack.join('Sara Web'),
    ).wait;
    final navigation = await start(tester, ali);
    final code = (await phone.rooms.create(
      const GameRules.doubleSix(results: 1),
    )).valueOrNull!;
    navigation.open('/room/$code');
    web = await WebPlayer.join(sara, code);
    addTearDown(web.close);
    final go = find.text('Start game with 2 players');
    await until(tester, go, seconds: 60, from: web);
    await tester.tap(go);
    final mine = await play(tester, 'app-host-result');
    expectSame(mine, await web.ending);
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('two strangers meet in Quick match and play for coins', (
    tester,
  ) async {
    final (ali, sara) = await (
      LocalStack.join('Ali Phone'),
      LocalStack.join('Sara Web'),
    ).wait;
    await (LocalStack.topUp(ali), LocalStack.topUp(sara)).wait;
    final navigation = await start(tester, ali);
    navigation.open('/quick/double_six');
    final go = find.text('PLAY');
    await until(tester, go);
    await tester.tap(go);
    await until(tester, find.textContaining('Looking for a player'));
    web = await WebPlayer.quick(sara);
    addTearDown(web.close);
    await until(tester, find.text('Opponent found!'), seconds: 60, from: web);
    final mine = await play(tester, 'app-quick-result');
    expectSame(mine, await web.ending);
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets("this app joins a room by the web app's link", (tester) async {
    final (ali, sara) = await (
      LocalStack.join('Ali Phone'),
      LocalStack.join('Sara Web'),
    ).wait;
    web = await WebPlayer.host(sara);
    addTearDown(web.close);
    final code = await web.code;
    final navigation = await start(tester, ali);
    navigation.open('/join/$code');
    final join = find.text('Join room');
    await until(tester, join);
    await tester.tap(join);
    final mine = await play(tester, 'app-join-result');
    expectSame(mine, await web.ending);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
