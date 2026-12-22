import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/local/local_database.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/remote/table_changes.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseNotificationsRepository implements NotificationsRepository {
  const SupabaseNotificationsRepository(this._backend);

  final Backend _backend;

  @override
  Stream<List<AppNotification>> watch({NotificationCategory? category}) =>
      _backend.copies!.inbox
          .watchNotifications(category: category?.name)
          .map(
            (rows) => [
              for (final row in rows)
                _notification({...row.body, 'read': row.read}),
            ],
          );

  @override
  Stream<Map<NotificationCategory, int>> watchUnread() =>
      _backend.copies!.inbox.watchUnread().map(
        (unread) => {
          for (final category in NotificationCategory.values)
            category: unread[category.name] ?? 0,
        },
      );

  /// The newest hundred, as the server sent them, for the sync.
  Future<Result<List<Json>>> newest() => _backend.rpc(
    'notif_list',
    params: const {'p_limit': newestCount},
    decode: (json) => asList(asJson(json)['items'], (row) => row),
  );

  static const newestCount = 100;

  @override
  Future<Result<NotificationPage>> page({
    NotificationCategory? category,
    int? before,
    int limit = 30,
  }) => _backend.rpc(
    'notif_list',
    params: {'p_cat': category?.name, 'p_before': before, 'p_limit': limit},
    decode: (answer) {
      final json = asJson(answer);
      final unread = asJsonOrNull(json['unread']) ?? const {};
      return NotificationPage(
        items: asList(json['items'], _notification),
        unread: {
          for (final category in NotificationCategory.values)
            category: unread.integer(category.name),
        },
      );
    },
  );

  @override
  Future<Result<int>> unread() =>
      _backend.rpc('notif_unread', decode: (json) => json! as int);

  @override
  Kept<WaitingCounts> waiting() => _backend.kept(
    'inbox_counts',
    decode: (answer) {
      final json = asJson(answer);
      return WaitingCounts(
        stash: json.integer('stash'),
        activities: json.integer('activities'),
      );
    },
  );

  @override
  Future<void> markRead(List<int> ids, {bool read = true}) async {
    if (ids.isEmpty) return;
    await _backend.act('notif_read', {
      'p_ids': ids,
      'p_read': read,
    }, show: (copies) => copies.inbox.markRead(ids, read: read));
  }

  /// Up to the newest one here: one that arrives before this is sent stays
  /// unread.
  @override
  Future<void> markAllRead({NotificationCategory? category}) async {
    final ids = await _ids((n) => !n.read, category: category);
    if (ids.isEmpty) return;
    await _backend.act('notif_read_upto', {
      'p_upto': ids.first,
      'p_cat': category?.name,
    }, show: (copies) => copies.inbox.markRead(ids));
  }

  // The web app's addresses start with '#'.
  @override
  Future<void> markPathRead(String path) async =>
      markRead(await _ids((n) => !n.read && n.body['href'] == '#$path'));

  @override
  Future<void> hide(List<int> ids, {bool hidden = true}) async {
    if (ids.isEmpty) return;
    await _backend.act('notif_hide', {
      'p_ids': ids,
      'p_hide': hidden,
    }, show: (copies) => copies.inbox.hide(ids, hidden: hidden));
  }

  @override
  Future<List<int>> clearRead() async {
    final ids = await _ids((n) => n.read);
    await hide(ids);
    return ids;
  }

  Future<List<int>> _ids(
    bool Function(SavedNotification notification) test, {
    NotificationCategory? category,
  }) async {
    final all = await _backend.copies!.inbox.notifications(
      category: category?.name,
    );
    return [
      for (final notification in all)
        if (test(notification)) notification.id,
    ];
  }

  @override
  Stream<void> changes() =>
      _backend.myChanges(const [(table: 'notifications', column: 'user_id')]);
}

AppNotification _notification(Json row) => AppNotification(
  id: row.integer('id'),
  category:
      NotificationCategory.values.asNameMap()[row['cat']] ??
      NotificationCategory.news,
  kind: row.text('kind'),
  title: row.text('title'),
  body: row.textOrNull('body'),
  at: row.time('at'),
  read: row.flag('read'),
  // The web app's addresses start with '#'. The rest is the same.
  path: row.textOrNull('href')?.replaceFirst('#', ''),
  data: asJsonOrNull(row['data']) ?? const {},
);
