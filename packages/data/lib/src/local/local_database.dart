import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:gn_data/src/local/storage_native.dart'
    if (dart.library.js_interop) 'package:gn_data/src/local/storage_web.dart';
import 'package:gn_data/src/local/tables.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:sqlite3/common.dart' show SqliteException;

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

  /// For tests, and where nothing can be kept.
  LocalDatabase.inMemory()
    : super(
        DatabaseConnection(Storage.inMemory(), closeStreamsSynchronously: true),
      );

  /// Opens the database at [path], which is only a name in a browser. A
  /// damaged one is replaced: nearly everything in it is a copy, and an app
  /// that opens beats one that doesn't.
  static Future<LocalDatabase> open(String path) async {
    final database = LocalDatabase(await Storage.open(path));
    try {
      await database._readAhead();
      return database;
    } on Object catch (error) {
      if (!_isDamaged(error)) rethrow;
      await database.close();
      await Storage.delete(path);
      return LocalDatabase(await Storage.open(path));
    }
  }

  /// The documents as they were last read or saved, by name.
  final documentsAtHand = <String, SavedDocument>{};

  /// One question for all of them, where every screen would ask for its own and
  /// wait. In a browser that takes a while each time.
  Future<void> _readAhead() async {
    for (final document in await select(documents).get()) {
      documentsAtHand[document.name] = document;
    }
  }

  static bool _isDamaged(Object error) {
    // From another thread the error arrives wrapped.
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
  Future<void> forgetPlayer() async {
    documentsAtHand.clear();
    await transaction(() async {
      for (final table in [..._copies, outbox]) {
        await delete(table).go();
      }
    });
    // Something may have been on its way into the database just before.
    documentsAtHand.clear();
  }
}
