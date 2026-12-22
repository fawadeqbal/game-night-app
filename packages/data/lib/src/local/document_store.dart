import 'package:drift/drift.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/local/local_database.dart';

/// Whole answers from the server, by name.
final class DocumentStore {
  const DocumentStore(this._database, {this._clock = const SystemClock()});

  final LocalDatabase _database;
  final Clock _clock;

  /// The document now and after every change. Null while there is none.
  Stream<SavedDocument?> watch(String name) => _named(name).watchSingleOrNull();

  Future<SavedDocument?> read(String name) => _named(name).getSingleOrNull();

  Future<void> save(String name, Object? body, {DateTime? at}) => _database
      .into(_database.documents)
      .insertOnConflictUpdate(
        DocumentsCompanion.insert(
          name: name,
          body: body,
          savedAt: (at ?? _clock.now()).toUtc(),
        ),
      );

  Future<void> remove(String name) => (_database.delete(
    _database.documents,
  )..where((d) => d.name.equals(name))).go();

  /// Removes what was last saved before [time], such as a leaderboard nobody
  /// opened again.
  Future<void> removeOlderThan(DateTime time) => (_database.delete(
    _database.documents,
  )..where((d) => d.savedAt.isSmallerThanValue(time.toUtc()))).go();

  SimpleSelectStatement<$DocumentsTable, SavedDocument> _named(String name) =>
      _database.select(_database.documents)..where((d) => d.name.equals(name));
}
