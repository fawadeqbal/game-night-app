import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/remote/table_changes.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseNotificationsRepository implements NotificationsRepository {
  const SupabaseNotificationsRepository(this._backend);

  final Backend _backend;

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
  Future<Result<WaitingCounts>> waiting() => _backend.rpc(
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
  Future<Result<void>> markRead(List<int> ids, {bool read = true}) =>
      _backend.run('notif_read', {'p_ids': ids, 'p_read': read});

  @override
  Future<Result<void>> markAllRead({NotificationCategory? category}) =>
      _backend.run('notif_read_all', {'p_cat': category?.name});

  @override
  Future<Result<void>> markPathRead(String path) =>
      _backend.run('notif_seen_href', {'p_href': '#$path'});

  @override
  Future<Result<void>> hide(List<int> ids, {bool hidden = true}) =>
      _backend.run('notif_hide', {'p_ids': ids, 'p_hide': hidden});

  @override
  Future<Result<int>> clearRead() =>
      _backend.rpc('notif_clear_read', decode: (json) => json! as int);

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
