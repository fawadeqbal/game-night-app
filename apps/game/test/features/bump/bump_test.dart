import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/bump/bump_sheet.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/nearby_phones.dart';
import '../../support/pump_app.dart';

/// Two friends hold their phones together. Ali's is the one of the test.
void main() {
  setUpAll(loadFonts);

  // Of two players, the one whose id comes first opens the table.
  const sara = ClosePhone(
    'SaraCode',
    CloseCard(userId: 'zz-sara', name: 'Sara'),
  );
  const omar = ClosePhone(
    'OmarCode',
    CloseCard(userId: '0-omar', name: 'Omar'),
  );

  late FakeServices fakes;

  Future<TestApp> start(
    WidgetTester tester, {
    Look look = Look.base,
    bool isOn = true,
    bool isOnline = true,
  }) async {
    fakes = FakeServices(account: ali)..connectivity.online.value = isOnline;
    if (isOn) fakes.settings.values['bump'] = 'on';
    fakes.bump.allowed = isOn ? NearbyAccess.ready : NearbyAccess.mustAsk;
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await tester.pump();
    return app;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
      // A stream that is let go of ends outside the test's own time.
      await tester.runAsync(() async {});
    }
  }

  Future<void> touch(WidgetTester tester, ClosePhone phone) async {
    fakes.bump.hold([phone]);
    await tester.pump();
    fakes.bump.bump(phone);
    await settle(tester);
  }

  List<Object?> told(ClosePhone phone) => [
    for (final (to, note) in fakes.bump.told)
      if (to == phone) note,
  ];

  String here(TestApp app) => app.navigation.path.last;

  testWidgets('is off, and asks nothing, until the player wants it', (
    tester,
  ) async {
    final app = await start(tester, isOn: false);
    app.navigation.open('/nearby');
    await settle(tester);
    expect(fakes.bump.shown, isNull);
    expect(fakes.bump.allowed, NearbyAccess.mustAsk);
    await tester.tap(find.text('Turn on'));
    await settle(tester);
    expect(fakes.bump.shown, CloseCard(userId: ali.id, name: ali.name));
    expect(find.textContaining('Knock your phones'), findsOne);
    app.navigation.open('/settings');
    await settle(tester);
    expect(fakes.settings.values['bump'], 'on');
  });

  testWidgets('says what to do when the phone does not let it', (tester) async {
    final app = await start(tester, isOn: false);
    fakes.bump.answer = NearbyAccess.refused;
    app.navigation.open('/nearby');
    await settle(tester);
    await tester.tap(find.text('Turn on'));
    await settle(tester);
    expect(find.textContaining('Bluetooth is not allowed'), findsOne);
    expect(fakes.bump.shown, isNull);
  });

  testWidgets('two phones touch, both say Play, and Ali opens the room', (
    tester,
  ) async {
    final app = await start(tester);
    await touch(tester, sara);
    expect(find.text('You and Sara'), findsOne);
    await tester.tap(find.text('Kat').last);
    await tester.pump();
    await tester.tap(find.text('Play Kat'));
    await settle(tester);
    expect(told(sara), [
      {'play': 'kat', 'online': true},
    ]);
    expect(find.textContaining('Waiting for Sara'), findsOne);
    fakes.bump.say(sara, const {'play': 'kat', 'online': true});
    await settle(tester);
    final code = here(app).split('/').last;
    expect(here(app), startsWith('/room/'));
    expect(told(sara).last, {'room': code});
    expect(find.byType(BumpSheet), findsNothing);
    // Nothing is looked for during a game.
    expect(fakes.bump.shown, isNull);
  });

  testWidgets('Omar opens it, and Ali comes', (tester) async {
    final app = await start(tester);
    fakes.bump.hold([omar]);
    await tester.pump();
    // Omar was faster, so the question is already there.
    fakes.bump.say(omar, const {'play': 'carrom', 'online': true});
    await settle(tester);
    expect(find.text('Omar wants to play Carrom.'), findsOne);
    await tester.tap(find.text('Play Carrom'));
    await settle(tester);
    expect(find.textContaining('Getting your table'), findsOne);
    fakes.bump.say(omar, const {'room': 'ABC123'});
    await tester.pump();
    await tester.pump();
    expect(here(app), anyOf('/join/ABC123', '/room/ABC123'));
  });

  testWidgets('without the internet they sit at a table nearby', (
    tester,
  ) async {
    final app = await start(tester, isOnline: false);
    await touch(tester, sara);
    await tester.tap(find.textContaining('Play ').last);
    await tester.pump();
    final offer = told(sara).single! as Map<String, Object?>;
    fakes.bump.say(sara, {'play': offer['play'], 'online': true});
    await settle(tester);
    final table = fakes.nearby.tables.single;
    final code = here(app).split('/').last;
    expect(told(sara).last, {'table': table.id, 'code': code});
    expect(find.byType(BigCode), findsOne);
  });

  testWidgets('and Ali finds the table that Omar opened', (tester) async {
    final app = await start(tester, isOnline: false);
    final friends = NearbyFriends(tester, fakes.nearby);
    final host = await friends.open('Omar', code: 'K7QX');
    await touch(tester, omar);
    fakes.bump.say(omar, const {'play': 'double_six', 'online': false});
    await settle(tester);
    await tester.tap(find.textContaining('Play Double'));
    await settle(tester);
    fakes.bump.say(omar, {'table': host.table.id, 'code': 'K7QX'});
    await settle(tester);
    await settle(tester);
    expect(here(app), '/room/K7QX');
    expect(host.snapshot!.players, hasLength(2));
    await friends.goHome();
  });

  testWidgets('a friend may say no', (tester) async {
    await start(tester);
    await touch(tester, sara);
    await tester.tap(find.textContaining('Play ').last);
    await settle(tester);
    fakes.bump.say(sara, const {'no': true});
    await settle(tester);
    expect(find.text('Sara said not now.'), findsOne);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.byType(BumpSheet), findsNothing);
    // And may think again.
    await touch(tester, sara);
    expect(find.text('Pick a game to play together.'), findsOne);
    await tester.tap(find.text('Not now'));
    await settle(tester);
    expect(told(sara).last, {'no': true});
    expect(find.byType(BumpSheet), findsNothing);
  });

  testWidgets('says when the other phone does not answer', (tester) async {
    await start(tester);
    await touch(tester, sara);
    fakes.bump.isDead = true;
    await tester.tap(find.textContaining('Play ').last);
    await settle(tester);
    expect(find.textContaining("Sara's phone did not answer"), findsOne);
  });

  testWidgets('gives up on a table that never comes', (tester) async {
    await start(tester);
    await touch(tester, omar);
    fakes.bump.say(omar, const {'play': 'kat', 'online': true});
    await settle(tester);
    await tester.tap(find.text('Play Kat'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 26));
    await settle(tester);
    expect(find.textContaining("Omar's phone did not answer"), findsOne);
  });

  testWidgets('goes when the friend takes their phone away', (tester) async {
    await start(tester);
    await touch(tester, sara);
    fakes.bump.hold([]);
    await settle(tester);
    expect(find.byType(BumpSheet), findsNothing);
  });

  testWidgets('no address comes in from another phone', (tester) async {
    final app = await start(tester);
    await touch(tester, omar);
    final before = here(app);
    // Before anything was agreed, and then something that is no code.
    fakes.bump.say(omar, const {'room': 'ABC123'});
    await settle(tester);
    expect(here(app), before);
    fakes.bump.say(omar, const {'play': 'kat', 'online': true});
    await settle(tester);
    await tester.tap(find.text('Play Kat'));
    await settle(tester);
    fakes.bump.say(omar, const {'room': '../wallet'});
    await settle(tester);
    expect(here(app), before);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
  });

  testWidgets('a friend who is close can be tapped too', (tester) async {
    final app = await start(tester);
    app.navigation.open('/nearby');
    fakes.bump.hold([sara]);
    await settle(tester);
    expect(find.text('Right next to you'), findsOne);
    await tester.tap(find.bySemanticsLabel('You and Sara'));
    await settle(tester);
    expect(find.byType(BumpSheet), findsOne);
  });

  testWidgets('for large letters, big fingers and a screen reader', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final handle = tester.ensureSemantics();
    final app = await start(tester, look: Look.small);
    app.navigation.open('/nearby');
    await touch(tester, sara);
    fakes.bump.say(sara, const {'play': 'carrom', 'online': true});
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.text('Sara wants to play Carrom.')),
      isSemantics(isLiveRegion: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
