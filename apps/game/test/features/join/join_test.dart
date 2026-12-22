import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _room = RoomPreview(
  code: 'MKEM2K',
  name: 'Friday night',
  game: GameKind.doubleSix,
  rules: GameRules.doubleSix(rerolls: 1),
  status: RoomStatus.lobby,
  players: 1,
  maxPlayers: 8,
  joined: false,
  hostName: 'Ali',
);

const _sara = Account(id: 'sara', isGuest: false, chosenName: 'Sara');

void main() {
  setUpAll(loadFonts);

  final link = InviteLink.room('MKEM2K');

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: _sara);
    fakes.rooms
      ..found = _room
      ..current = sampleLobby(players: const [aliInRoom, saraInRoom]);
  });

  Future<TestApp> start(WidgetTester tester, {Look look = Look.base}) {
    look.wear(tester, fakes);
    return pumpApp(tester, fakes);
  }

  for (final look in Look.values) {
    testWidgets('looks like the web (${look.name})', (tester) async {
      final app = await start(tester, look: look);
      await app.link(link);
      await look.check(tester, 'room/join-invite', within: .3);
    });
  }

  testWidgets('a tap on the link, and one more to be in', (tester) async {
    final app = await start(tester);
    await app.link(link);
    expect(find.text('Ali invited you to'), findsOneWidget);
    await tester.tap(find.text('Join room'));
    await tester.pumpAndSettle();
    expect(fakes.rooms.asked, ['join MKEM2K']);
    expect(app.path, ['/', '/room/MKEM2K']);
    expect(find.text('Waiting for Ali to start'), findsOneWidget);
  });

  testWidgets('someone asked to be a partner sits with who asked', (
    tester,
  ) async {
    fakes.rooms.found = _room.copyWith(
      game: GameKind.carrom,
      rules: const GameRules.carrom(players: 4),
    );
    final app = await start(tester);
    await app.link(InviteLink.room('MKEM2K', place: 2));
    await tester.tap(find.text('Join room'));
    await tester.pumpAndSettle();
    expect(fakes.rooms.asked, ['join MKEM2K', 'seat 2']);
    expect(app.path, ['/', '/room/MKEM2K']);
  });

  testWidgets('the link waits for a new player to sign in and pick a name', (
    tester,
  ) async {
    fakes.auth.account.value = null;
    final app = await start(tester);
    await app.link(link);
    expect(app.path.last, '/login');
    fakes.auth.account.value = const Account(id: 'new', isGuest: false);
    await tester.pumpAndSettle();
    expect(app.path.last, '/name');
    fakes.auth.account.value = _sara;
    await tester.pumpAndSettle();
    expect(app.path.last, '/join/MKEM2K');
    expect(find.text('Join room'), findsOneWidget);
  });

  testWidgets('someone in the room already goes straight in', (tester) async {
    fakes.rooms.found = _room.copyWith(joined: true);
    final app = await start(tester);
    await app.link(link);
    expect(app.path, ['/', '/room/MKEM2K']);
  });

  testWidgets('a full room says so, and offers a new one', (tester) async {
    fakes.rooms.found = _room.copyWith(players: 8);
    final app = await start(tester);
    await app.link(link);
    expect(find.text('This room is full.'), findsOneWidget);
    expect(find.text('Join room'), findsNothing);

    // Someone leaves.
    fakes.rooms.found = _room.copyWith(players: 7);
    await tester.tap(find.text('Check again'));
    await tester.pumpAndSettle();
    expect(find.text('Join room'), findsOneWidget);

    fakes.rooms.found = _room.copyWith(status: RoomStatus.playing);
    await app.back();
    await app.link(link);
    expect(find.textContaining('already started'), findsOneWidget);
    await tester.tap(find.text('Start your own room'));
    await tester.pumpAndSettle();
    expect(app.path, ['/', '/new/double_six']);
  });

  testWidgets('a refusal stays on the screen', (tester) async {
    fakes.rooms.choiceFailure = const RuleFailure('rule', 'You were removed');
    final app = await start(tester);
    await app.link(link);
    await tester.tap(find.text('Join room'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Notice, 'You were removed'), findsOneWidget);
  });

  testWidgets('an unknown code', (tester) async {
    fakes.rooms.found = null;
    final app = await start(tester);
    await app.link(link);
    expect(find.text('Not found'), findsOneWidget);
    expect(find.textContaining('the code MKEM2K'), findsOneWidget);
  });

  testWidgets('a code of a tournament opens the tournament', (tester) async {
    fakes.rooms.found = null;
    fakes.tournaments.found = const TournamentPreview(
      code: 'MKEM2K',
      name: 'Eid cup',
      game: GameKind.doubleSix,
      rules: GameRules.doubleSix(),
      format: TournamentFormat.knockout,
      status: TournamentStatus.registration,
      players: 2,
      maxPlayers: 8,
      fee: 0,
      pot: 0,
      joined: false,
      canJoin: true,
    );
    final app = await start(tester);
    await app.link(link);
    expect(app.path, ['/', '/t/MKEM2K']);
  });

  testWidgets('a bad connection can be tried again', (tester) async {
    fakes.rooms.failure = const NetworkFailure('');
    final app = await start(tester);
    await app.link(link);
    expect(find.text('Something went wrong'), findsOneWidget);
    fakes.rooms.failure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Join room'), findsOneWidget);
  });
}
