import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

/// Storage in a browser: SQLite as WebAssembly, on a worker of its own. The
/// two files come with the app, in `apps/game/web/db`. Each is the one released
/// with the version of the package in its name; `storage_files_test` says when
/// the package has moved on.
abstract final class Storage {
  // Whole addresses, because the worker lives in another folder.
  static final _sqlite = Uri.base.resolve('db/sqlite3-3.9.3.wasm');
  static final _worker = Uri.base.resolve('db/drift_worker-2.36.0.js');

  static QueryExecutor inMemory() => LazyDatabase(() async {
    final sqlite = await WasmSqlite3.loadFromUrl(_sqlite);
    sqlite.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
    return WasmDatabase.inMemory(sqlite);
  });

  /// Opens the database called [name], the best way this browser offers. All
  /// tabs share it.
  static Future<QueryExecutor> open(String name) async =>
      (await WasmDatabase.open(
        databaseName: name,
        sqlite3Uri: _sqlite,
        driftWorkerUri: _worker,
      )).resolvedExecutor;

  static Future<void> delete(String name) async {
    final found = await WasmDatabase.probe(
      sqlite3Uri: _sqlite,
      driftWorkerUri: _worker,
      databaseName: name,
    );
    for (final database in found.existingDatabases) {
      if (database.$2 == name) await found.deleteDatabase(database);
    }
  }
}
