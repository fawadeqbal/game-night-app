import 'package:drift/drift.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/local/local_database.dart';
import 'package:gn_data/src/remote/json.dart';

/// Finished games and their replays.
final class GameStore {
  const GameStore(this._database, {this._clock = const SystemClock()});

  /// How many games and replays are kept.
  static const keptGames = 200;
  static const keptReplays = 50;

  final LocalDatabase _database;
  final Clock _clock;

  /// Newest first.
  Stream<List<SavedGame>> watch({int limit = keptGames}) =>
      (_database.select(_database.games)
            ..orderBy([(g) => OrderingTerm.desc(g.finishedAt)])
            ..limit(limit))
          .watch();

  Future<SavedGame?> read(String id) => (_database.select(
    _database.games,
  )..where((g) => g.id.equals(id))).getSingleOrNull();

  /// Saves games as the server lists them, then lets the oldest go. A replay
  /// that is already here stays.
  Future<void> saveAll(Iterable<Json> rows) => _database.transaction(() async {
    await _database.batch((batch) {
      for (final row in rows) {
        final game = _companion(row);
        batch.insert(_database.games, game, onConflict: DoUpdate((_) => game));
      }
    });
    await _trim();
  });

  /// Saves a game with its replay.
  Future<void> saveReplay(Json row) => _database.transaction(() async {
    await _database
        .into(_database.games)
        .insertOnConflictUpdate(
          _companion(row).copyWith(
            moves: Value(row['moves'] as List?),
            movesOpenedAt: Value(_clock.now().toUtc()),
          ),
        );
    await _trim();
  });

  /// Notes that a replay was watched, so it is kept longer.
  Future<void> touchReplay(String id) =>
      (_database.update(_database.games)
            ..where((g) => g.id.equals(id) & g.moves.isNotNull()))
          .write(GamesCompanion(movesOpenedAt: Value(_clock.now().toUtc())));

  static GamesCompanion _companion(Json row) => GamesCompanion.insert(
    id: row.text('id'),
    finishedAt: row.time('finished_at'),
    body: {...row}..remove('moves'),
  );

  Future<void> _trim() async {
    final games = _database.games;
    final kept = _database.selectOnly(games)
      ..addColumns([games.id])
      ..orderBy([OrderingTerm.desc(games.finishedAt)])
      ..limit(keptGames);
    await (_database.delete(games)..where((g) => g.id.isNotInQuery(kept))).go();

    final replays = _database.selectOnly(games)
      ..addColumns([games.id])
      ..where(games.moves.isNotNull())
      ..orderBy([OrderingTerm.desc(games.movesOpenedAt)])
      ..limit(keptReplays);
    await (_database.update(
      games,
    )..where((g) => g.moves.isNotNull() & g.id.isNotInQuery(replays))).write(
      const GamesCompanion(moves: Value(null), movesOpenedAt: Value(null)),
    );
  }
}
