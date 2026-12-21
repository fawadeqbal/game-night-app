import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart';
import 'package:gn_data/src/local/tables.dart';
import 'package:gn_data/src/remote/json.dart';

part 'local_database.g.dart';

/// The copy of the player's data on this phone, which the screens read.
@DriftDatabase(
  tables: [
    Documents,
    Games,
    WalletEntries,
    Notifications,
    SyncState,
    Settings,
    Outbox,
  ],
)
final class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.e);

  /// For tests.
  LocalDatabase.inMemory()
    : super(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );

  /// Opens the database in [file], on its own thread so reading never makes
  /// the game stutter. A damaged file is replaced: nearly everything in it is
  /// a copy, and an app that opens beats one that doesn't.
  static Future<LocalDatabase> open(File file) async {
    final database = LocalDatabase(_connect(file));
    try {
      await database.customSelect('SELECT count(*) FROM documents').get();
      return database;
    } on Object catch (error) {
      if (!_isDamaged(error)) rethrow;
      await database.close();
      for (final suffix in const ['', '-wal', '-shm']) {
        final part = File('${file.path}$suffix');
        if (part.existsSync()) part.deleteSync();
      }
      return LocalDatabase(_connect(file));
    }
  }

  static QueryExecutor _connect(File file) => NativeDatabase.createInBackground(
    file,
    setup: (database) => database
      // Reading goes on while something is written.
      ..execute('PRAGMA journal_mode = WAL')
      ..execute('PRAGMA synchronous = NORMAL')
      ..execute('PRAGMA busy_timeout = 5000'),
  );

  static bool _isDamaged(Object error) {
    // From another isolate the error arrives wrapped.
    final cause = error is DriftRemoteException ? error.remoteCause : error;
    // SQLITE_CORRUPT and SQLITE_NOTADB.
    return cause is SqliteException &&
        const {11, 26}.contains(cause.resultCode);
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // Copies are made again rather than converted. A change to `settings`
      // or `outbox` needs a real step here, with a test.
      for (final table in _copies) {
        await migrator.deleteTable(table.actualTableName);
      }
      await migrator.createAll();
    },
  );

  List<TableInfo<Table, Object?>> get _copies => [
    documents,
    games,
    walletEntries,
    notifications,
    syncState,
  ];

  /// Forgets the player, when they sign out. The settings stay: they belong to
  /// the phone and say nothing about who used it.
  Future<void> forgetPlayer() => transaction(() async {
    for (final table in [..._copies, outbox]) {
      await delete(table).go();
    }
  });
}
