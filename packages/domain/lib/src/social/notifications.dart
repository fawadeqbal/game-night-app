import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/kept.dart';

part 'notifications.freezed.dart';

enum NotificationCategory { friends, games, rewards, news }

/// A line in the inbox.
@freezed
abstract class AppNotification with _$AppNotification {
  const factory AppNotification({
    required int id,
    required NotificationCategory category,
    required String kind,
    required String title,
    required DateTime at,
    required bool read,
    String? body,

    /// Where it leads, as a path in the app such as `/room/ABC123`.
    String? path,
    @Default(<String, Object?>{}) Map<String, Object?> data,
  }) = _AppNotification;
}

@freezed
abstract class NotificationPage with _$NotificationPage {
  const factory NotificationPage({
    required List<AppNotification> items,

    /// How many are unread in each category, whatever page this is.
    required Map<NotificationCategory, int> unread,
  }) = _NotificationPage;
}

/// The numbers on the badges.
@freezed
abstract class WaitingCounts with _$WaitingCounts {
  const factory WaitingCounts({
    /// Rewards in the stash.
    @Default(0) int stash,

    /// Finished activities to collect.
    @Default(0) int activities,
  }) = _WaitingCounts;
}

abstract interface class NotificationsRepository {
  /// The newest kept on this phone, newest first, now and after every change.
  Stream<List<AppNotification>> watch({NotificationCategory? category});

  /// How many of those are unread, by category.
  Stream<Map<NotificationCategory, int>> watchUnread();

  /// Newest first. Pass the last id for more.
  Future<Result<NotificationPage>> page({
    NotificationCategory? category,
    int? before,
    int limit = 30,
  });

  Future<Result<int>> unread();
  Kept<WaitingCounts> waiting();

  // These go through the `Outbox`: `watch` changes at once.

  Future<void> markRead(List<int> ids, {bool read = true});
  Future<void> markAllRead({NotificationCategory? category});

  /// Marks read whatever leads to [path], because the player is there now.
  Future<void> markPathRead(String path);

  /// Hides notifications, or brings them back for an undo.
  Future<void> hide(List<int> ids, {bool hidden = true});

  /// Hides everything read, and says which went, for an undo.
  Future<List<int>> clearRead();

  /// Says when the inbox may have changed.
  Stream<void> changes();
}
