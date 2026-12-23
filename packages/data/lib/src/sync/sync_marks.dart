import 'package:drift/drift.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/local/local_database.dart';

/// How far each kind of data has been copied, and whose it is.
final class SyncMarks {
  const SyncMarks(this._database, {this._clock = const SystemClock()});

  static const _owner = 'player';

  final LocalDatabase _database;
  final Clock _clock;

  Future<SyncMark?> read(String name) => (_database.select(
    _database.syncState,
  )..where((s) => s.name.equals(name))).getSingleOrNull();

  Future<String?> cursor(String name) async => (await read(name))?.cursor;

  /// Notes that [name] is up to date. The [cursor] stays when none is given.
  Future<void> done(String name, {String? cursor}) {
    final mark = SyncStateCompanion.insert(
      name: name,
      syncedAt: _clock.now().toUtc(),
      cursor: Value.absentIfNull(cursor),
    );
    return _database
        .into(_database.syncState)
        .insert(mark, onConflict: DoUpdate((_) => mark));
  }

  /// How long ago each kind of data was copied, by name. One question for all,
  /// because in a browser every question to the database takes a while.
  Future<Map<String, Duration>> ages() async {
    final marks = await _database.select(_database.syncState).get();
    final now = _clock.now().toUtc();
    return {for (final mark in marks) mark.name: now.difference(mark.syncedAt)};
  }

  /// Makes the database [playerId]'s. Whatever another player left is wiped
  /// first.
  Future<void> claimFor(String? playerId) async {
    final owner = await cursor(_owner);
    if (owner == playerId && playerId != null) return;
    await _database.forgetPlayer();
    if (playerId != null) await done(_owner, cursor: playerId);
  }
}
