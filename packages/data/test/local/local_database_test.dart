import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/local/document_store.dart';
import 'package:gn_data/src/local/game_store.dart';
import 'package:gn_data/src/local/inbox_store.dart';
import 'package:gn_data/src/local/local_database.dart';
import 'package:gn_data/src/local/settings_store.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:test/test.dart';

final _start = DateTime.utc(2026, 12, 22);

Json _game(int n, {Object? moves}) => {
  'id': 'g$n',
  'finished_at': _start.add(Duration(minutes: n)).toIso8601String(),
  'room_name': 'Game $n',
  'moves': ?moves,
};

Json _note(int id, {String category = 'games', bool read = false}) => {
  'id': id,
  'cat': category,
  'read': read,
};

void main() {
  late LocalDatabase database;
  late FixedClock clock;

  // The tests that use a file have a second database open, on another file.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() {
    database = LocalDatabase.inMemory();
    clock = FixedClock(_start);
  });
  tearDown(() => database.close());

  test('a document is told to its watchers each time it changes', () async {
    final documents = DocumentStore(database, clock: clock);
    final seen = expectLater(
      documents.watch('progress').map((d) => d?.body),
      emitsInOrder([
        null,
        {'coins': 5},
        {'coins': 9},
        null,
      ]),
    );
    await pumpEventQueue();
    await documents.save('progress', {'coins': 5});
    await pumpEventQueue();
    await documents.save('progress', {'coins': 9});
    expect((await documents.read('progress'))?.savedAt, _start);
    await pumpEventQueue();
    await documents.remove('progress');
    await seen;
  });

  test('a document is at hand from the moment the app opens', () async {
    final folder = Directory.systemTemp.createTempSync('at_hand');
    addTearDown(() => folder.deleteSync(recursive: true));
    final path = '${folder.path}/game.db';
    final first = await LocalDatabase.open(path);
    final before = DocumentStore(first, clock: clock);
    expect(before.atHand('progress'), isNull);
    await before.save('progress', {'coins': 5});
    await before.save('club', {'name': 'Kings'});
    await before.save('club', null);
    await first.close();

    final second = await LocalDatabase.open(path);
    addTearDown(second.close);
    final documents = DocumentStore(second, clock: clock);
    expect(documents.atHand('progress')?.body, {'coins': 5});
    expect(documents.atHand('club'), isNotNull);
    expect(documents.atHand('club')?.body, isNull);
    await documents.save('progress', {'coins': 9});
    expect(documents.atHand('progress')?.body, {'coins': 9});
    await documents.remove('club');
    expect(documents.atHand('club'), isNull);
    await second.forgetPlayer();
    expect(documents.atHand('progress'), isNull);
  });

  group('games', () {
    test('a list never loses a replay that is already here', () async {
      final games = GameStore(database, clock: clock);
      await games.saveReplay(
        _game(
          1,
          moves: [
            [1, 2],
          ],
        ),
      );
      await games.saveAll([_game(1), _game(2)]);
      expect((await games.read('g1'))?.moves, [
        [1, 2],
      ]);
      expect((await games.watch().first).map((g) => g.id), ['g2', 'g1']);
      expect((await games.read('g1'))?.body, isNot(contains('moves')));
    });

    test('keeps the newest 200 games', () async {
      final games = GameStore(database, clock: clock);
      await games.saveAll([for (var n = 0; n < 230; n++) _game(n)]);
      final kept = await games.watch(limit: 500).first;
      expect(kept, hasLength(200));
      expect(kept.first.id, 'g229');
      expect(kept.last.id, 'g30');
    });

    test('keeps the 50 replays watched last', () async {
      final games = GameStore(database, clock: clock);
      for (var n = 0; n < 50; n++) {
        await games.saveReplay(_game(n, moves: [n]));
        clock.advance(const Duration(minutes: 1));
      }
      await games.touchReplay('g0');
      clock.advance(const Duration(minutes: 1));
      await games.saveReplay(_game(50, moves: [50]));
      expect((await games.read('g0'))?.moves, isNotNull);
      expect((await games.read('g1'))?.moves, isNull);
      expect(await games.watch().first, hasLength(51));
    });
  });

  group('inbox', () {
    test('counts unread by category, and reading changes it here', () async {
      final inbox = InboxStore(database);
      await inbox.saveNotifications([
        _note(1),
        _note(2),
        _note(3, category: 'news'),
        _note(4, category: 'news', read: true),
      ]);
      expect(await inbox.watchUnread().first, {'games': 2, 'news': 1});
      await inbox.markRead([1]);
      expect(await inbox.watchUnread().first, {'games': 1, 'news': 1});
      await inbox.markRead([2]);
      expect(await inbox.watchUnread().first, {'news': 1});
      await inbox.markRead([3]);
      expect(await inbox.watchUnread().first, isEmpty);
    });

    test('a new first page removes what was hidden elsewhere', () async {
      final inbox = InboxStore(database);
      await inbox.saveNotifications([for (var id = 6; id > 0; id--) _note(id)]);
      await inbox.saveNewest([_note(7), _note(6), _note(4)], isAll: false);
      Future<List<int>> ids() async => [
        for (final n in await inbox.watchNotifications().first) n.id,
      ];
      expect(await ids(), [7, 6, 4, 3, 2, 1]);
      await inbox.saveNewest([_note(7)], isAll: true);
      expect(await ids(), [7]);
      await inbox.saveNewest([], isAll: true);
      expect(await ids(), isEmpty);
    });

    test('the wallet reads newest first', () async {
      final inbox = InboxStore(database);
      await inbox.saveWallet([
        {'id': 1, 'coins': 5},
        {'id': 2, 'coins': -5},
      ]);
      expect((await inbox.watchWallet().first).map((w) => w.id), [2, 1]);
    });
  });

  test('signing out forgets the player and keeps the settings', () async {
    final settings = SettingsStore(database);
    await settings.set('board', 'emerald');
    await settings.set('sound', 'off');
    await settings.set('sound', null);
    await DocumentStore(database).save('profile', {'name': 'Ali'});
    await GameStore(database).saveAll([_game(1)]);
    await database
        .into(database.outbox)
        .insert(
          OutboxCompanion.insert(
            requestId: 'r1',
            action: 'equip',
            params: const {},
            createdAt: _start,
          ),
        );

    await database.forgetPlayer();
    for (final table in database.allTables) {
      final rows = await database.select(table).get();
      expect(
        rows,
        table.actualTableName == 'settings' ? hasLength(1) : isEmpty,
        reason: table.actualTableName,
      );
    }
    expect(await settings.all(), {'board': 'emerald'});
    expect(await settings.watch('board').first, 'emerald');
  });

  group('the file', () {
    late Directory folder;
    late File file;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('gn_database');
      file = File('${folder.path}/game_night.db');
    });
    tearDown(() => folder.deleteSync(recursive: true));

    test('keeps what was saved', () async {
      final first = await LocalDatabase.open(file.path);
      await SettingsStore(first).set('board', 'emerald');
      await first.close();
      final second = await LocalDatabase.open(file.path);
      expect(await SettingsStore(second).all(), {'board': 'emerald'});
      await second.close();
    });

    test('starts again when it is damaged', () async {
      file.writeAsStringSync('not a database ' * 500);
      final opened = await LocalDatabase.open(file.path);
      await SettingsStore(opened).set('board', 'emerald');
      expect(await SettingsStore(opened).all(), hasLength(1));
      await opened.close();
    });
  });

  test('dates are kept to the moment, in UTC', () async {
    final moment = DateTime.utc(2026, 12, 22, 3, 4, 5, 678);
    await database
        .into(database.syncState)
        .insert(
          SyncStateCompanion.insert(
            name: 'games',
            syncedAt: moment,
            cursor: const Value('41'),
          ),
        );
    final mark = await database.select(database.syncState).getSingle();
    expect(mark.syncedAt, moment);
    expect(mark.cursor, '41');
  });
}
