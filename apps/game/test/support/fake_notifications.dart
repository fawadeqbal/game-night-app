import 'package:flutter_test/flutter_test.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_kept.dart';

final class FakeNotifications extends Fake implements NotificationsRepository {
  final counts = FakeKept<WaitingCounts>();
  final byCategory = Watched<Map<NotificationCategory, int>>(const {});

  @override
  Stream<Map<NotificationCategory, int>> watchUnread() => byCategory.watch();

  @override
  Kept<WaitingCounts> waiting() => counts;

  /// Everything in the inbox, newest first, and what was put away.
  final lines = Watched<List<AppNotification>>(const []);
  final hidden = <int>{};
  final pathsRead = <String>[];

  @override
  Stream<List<AppNotification>> watch({NotificationCategory? category}) =>
      lines.watch().map(
        (all) => [
          for (final line in all)
            if (!hidden.contains(line.id) &&
                (category == null || line.category == category))
              line,
        ],
      );

  @override
  Future<void> markRead(List<int> ids, {bool read = true}) async =>
      lines.value = [
        for (final line in lines.value)
          ids.contains(line.id) ? line.copyWith(read: read) : line,
      ];

  @override
  Future<void> markAllRead({NotificationCategory? category}) => markRead([
    for (final line in lines.value)
      if (category == null || line.category == category) line.id,
  ]);

  @override
  Future<void> markPathRead(String path) async => pathsRead.add(path);

  @override
  Future<void> hide(List<int> ids, {bool hidden = true}) async {
    hidden ? this.hidden.addAll(ids) : this.hidden.removeAll(ids);
    lines.value = [...lines.value];
  }

  @override
  Future<List<int>> clearRead() async {
    final read = [
      for (final line in lines.value)
        if (line.read && !hidden.contains(line.id)) line.id,
    ];
    await hide(read);
    return read;
  }
}
