import 'package:drift/drift.dart';
import 'package:gn_data/src/local/local_database.dart';
import 'package:gn_data/src/remote/json.dart';

/// Notifications and wallet lines: lists that only grow at the top.
final class InboxStore {
  const InboxStore(this._database);

  /// How many lines of each are kept.
  static const kept = 200;

  final LocalDatabase _database;

  Stream<List<SavedNotification>> watchNotifications({String? category}) =>
      _notifications(category).watch();

  Future<List<SavedNotification>> notifications({String? category}) =>
      _notifications(category).get();

  SimpleSelectStatement<$NotificationsTable, SavedNotification> _notifications(
    String? category,
  ) {
    final query = _database.select(_database.notifications)
      ..where((n) => n.hidden.equals(false))
      ..orderBy([(n) => OrderingTerm.desc(n.id)]);
    if (category != null) query.where((n) => n.category.equals(category));
    return query;
  }

  /// Unread notifications by category.
  Stream<Map<String, int>> watchUnread() {
    final table = _database.notifications;
    final count = table.id.count();
    final query = _database.selectOnly(table)
      ..addColumns([table.category, count])
      ..where(table.read.equals(false) & table.hidden.equals(false))
      ..groupBy([table.category]);
    return query.watch().map(
      (rows) => {
        for (final row in rows) row.read(table.category)!: row.read(count)!,
      },
    );
  }

  /// Replaces the newest page. What the server no longer has in that stretch
  /// was hidden or cleared somewhere else, so it goes here too.
  Future<void> saveNewest(List<Json> rows, {required bool isAll}) =>
      _database.transaction(() async {
        final table = _database.notifications;
        final oldest = rows.isEmpty ? 0 : rows.last.integer('id');
        await (_database.delete(table)..where(
              (n) => isAll
                  ? const Constant(true)
                  : n.id.isBiggerOrEqualValue(oldest),
            ))
            .go();
        await saveNotifications(rows);
        await _keepNewest(table, table.id);
      });

  Future<void> saveNotifications(Iterable<Json> rows) => _database.batch(
    (batch) => batch.insertAllOnConflictUpdate(_database.notifications, [
      for (final row in rows)
        NotificationsCompanion.insert(
          id: Value(row.integer('id')),
          category: row.text('cat'),
          read: row.flag('read'),
          body: row,
        ),
    ]),
  );

  Future<void> markRead(List<int> ids, {bool read = true}) =>
      _change(ids, NotificationsCompanion(read: Value(read)));

  /// Hidden ones are read too, as on the server. They stay here for an undo,
  /// until the next sync leaves them out.
  Future<void> hide(List<int> ids, {bool hidden = true}) => _change(
    ids,
    NotificationsCompanion(
      hidden: Value(hidden),
      read: hidden ? const Value(true) : const Value.absent(),
    ),
  );

  Future<void> _change(List<int> ids, NotificationsCompanion change) =>
      (_database.update(
        _database.notifications,
      )..where((n) => n.id.isIn(ids))).write(change);

  /// Newest first.
  Stream<List<SavedWalletEntry>> watchWallet() =>
      (_database.select(_database.walletEntries)
            ..orderBy([(w) => OrderingTerm.desc(w.id)])
            ..limit(kept))
          .watch();

  Future<void> saveWallet(Iterable<Json> rows) =>
      _database.transaction(() async {
        final table = _database.walletEntries;
        await _database.batch(
          (batch) => batch.insertAllOnConflictUpdate(table, [
            for (final row in rows)
              WalletEntriesCompanion.insert(
                id: Value(row.integer('id')),
                body: row,
              ),
          ]),
        );
        await _keepNewest(table, table.id);
      });

  Future<void> _keepNewest(TableInfo<Table, Object?> table, Column<int> id) {
    final newest = _database.selectOnly(table)
      ..addColumns([id])
      ..orderBy([OrderingTerm.desc(id)])
      ..limit(kept);
    return (_database.delete(
      table,
    )..where((_) => id.isNotInQuery(newest))).go();
  }
}
