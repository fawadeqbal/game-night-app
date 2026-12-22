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

  /// Whether [name] was copied less than [age] ago. Not when that lies in the
  /// future: then the phone's clock was wrong at some point.
  Future<bool> isFresh(String name, Duration age) async {
    final mark = await read(name);
    if (mark == null) return false;
    final since = _clock.now().toUtc().difference(mark.syncedAt);
    return !since.isNegative && since < age;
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
