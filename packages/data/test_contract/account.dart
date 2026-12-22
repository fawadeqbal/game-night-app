import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import 'harness.dart';

void accountContracts() {
  late Player leaver;
  late Player sara;

  setUp(() async {
    [leaver, sara] = await Future.wait([
      Player.join('Zed'),
      Player.join('Sara'),
    ]);
  });
  tearDown(() => Future.wait([leaver.dispose(), sara.dispose()]));

  Future<Result<void>> delete(Player player) async {
    final auth = SupabaseAuthRepository(player.backend, MemorySessionStore());
    addTearDown(auth.dispose);
    final result = await auth.deleteAccount();
    if (result.isOk) expect(auth.current, isNull);
    return result;
  }

  test('a browser goes on the notification list and comes off it', () async {
    const address = AlertAddress(
      endpoint: 'https://push.example/contract',
      publicKey: 'key',
      secret: 'secret',
    );
    final alerts = SupabaseAlertsRepository(sara.backend);
    expect(await alerts.save(address), isA<Ok<void>>());
    expect(await alerts.save(address), isA<Ok<void>>(), reason: 'once more');
    expect(await alerts.remove(address), isA<Ok<void>>());
    expect(await alerts.remove(address), isA<Ok<void>>(), reason: 'gone');
  });

  test('a phone says what it is, but nobody reads it back', () async {
    final database = LocalDatabase.inMemory();
    addTearDown(database.close);
    final devices = SupabaseDevicesRepository(
      sara.backend,
      SettingsStore(database),
      () async => const DeviceFacts(
        platform: DevicePlatform.android,
        model: 'SM-A546E',
        screen: (1080, 2340),
        memory: 7500,
      ),
    );
    expect(await devices.tell(), isA<Ok<void>>());
    final seen = await sara.backend.rpc('admin_devices_list', decode: (v) => v);
    expect(seen, isA<Err<Object?>>());
  });

  test('whoever is online was here, so the clean-up keeps them', () async {
    Future<Object?> lastSeen() async => (await sara.backend.client
        .from('player_progress')
        .select('last_seen')
        .single())['last_seen'];
    expect(await lastSeen(), isNull);
    final watching = sara.online.watch().listen((_) {});
    addTearDown(watching.cancel);
    for (var i = 0; i < 20 && await lastSeen() == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(await lastSeen(), isNotNull);
  });

  test('a deleted account takes nothing of others along', () async {
    await leaver.befriend(sara);

    // A game in the middle, which deleting gives up.
    final code = (await leaver.rooms.create(const GameRules.kat())).value;
    (await sara.rooms.join(code)).value;
    final id = (await sara.rooms.load(code)).value!.room.id;
    (await leaver.rooms.start(id)).value;
    (await leaver.rooms.boardReady(id)).value;
    (await sara.rooms.boardReady(id)).value;

    (await leaver.clubs.create(
      name: 'Club ${Player.unique(5)}',
      tag: Player.unique(4),
      emblem: ClubEmblem.lion,
    )).value;
    final club = (await leaver.clubs.club().load()).value!;
    (await sara.clubs.join(club.code!)).value;

    final cup = (await leaver.tournaments.create(
      name: 'Cup',
      rules: const GameRules.kat(),
      maxPlayers: 4,
    )).value;
    (await sara.tournaments.join(cup)).value;

    (await delete(leaver)).value;

    expect((await sara.friends.all().load()).value, isEmpty);
    expect((await sara.profiles.player(leaver.id).load()).value, isNull);
    final notices = (await sara.inbox.page()).value.items;
    expect('$notices', isNot(contains(leaver.name)));

    final room = (await sara.rooms.load(code)).value!;
    expect(room.room.hostId, sara.id);
    expect(room.players.single.userId, sara.id);
    expect((await sara.clubs.club().load()).value!.members, hasLength(1));
    final tournament = (await sara.tournaments.byCode(cup)).value!;
    expect(tournament.tournament.hostId, sara.id);

    final game = (await sara.history.mine()).value.single;
    expect('$game', contains('Deleted player'));
    expect('$game', isNot(contains(leaver.name)));
  });

  test('not in the middle of a tournament', () async {
    final cup = (await leaver.tournaments.create(
      name: 'Cup',
      rules: const GameRules.kat(),
      maxPlayers: 4,
    )).value;
    (await sara.tournaments.join(cup)).value;
    final id = (await sara.tournaments.byCode(cup)).value!.tournament.id;
    (await leaver.tournaments.start(id)).value;
    expect((await delete(leaver)).failure, isA<RuleFailure>());

    final match = (await sara.tournaments.byCode(cup)).value!.nextFor(sara.id)!;
    (await leaver.tournaments.openRoom(match.id!)).value;
    (await leaver.tournaments.award(match.id!, winnerId: leaver.id)).value;
    (await delete(leaver)).value;

    // The bracket stays for Sara.
    final card = (await sara.tournaments.card(id)).value!;
    expect(card.tournament.status, TournamentStatus.finished);
    expect('$card', contains('Deleted player'));
    expect('$card', isNot(contains(leaver.name)));
  });
}
