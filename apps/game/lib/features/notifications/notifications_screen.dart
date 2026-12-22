import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/alerts.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/alerts/alerts_card.dart';
import 'package:game_night/features/notifications/notice_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The newest lines this phone keeps, in one category or in all.
final _linesProvider = StreamProvider.autoDispose
    .family<List<AppNotification>, NotificationCategory?>((ref, category) {
      ref.watch(accountProvider.select((account) => account?.id));
      return ref
          .watch(servicesProvider)
          .notifications
          .watch(category: category);
    });

/// The inbox: what happened while the player was away, by day.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen(this.tab, {super.key});

  /// The category to show, or null for all of them.
  final String? tab;

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  late NotificationCategory? _category = NotificationCategory.values
      .asNameMap()[widget.tab];

  NotificationsRepository get _inbox =>
      ref.read(servicesProvider).notifications;
  Toasts get _toasts => ref.read(toastsProvider.notifier);

  Future<void> _readAll() async {
    final words = AppLocalizations.of(context);
    await _inbox.markAllRead(category: _category);
    _toasts.show(words.noticesAllRead, ToastKind.ok);
  }

  Future<void> _clearRead() async {
    final words = AppLocalizations.of(context);
    final inbox = _inbox;
    final gone = await inbox.clearRead();
    if (gone.isEmpty) return _toasts.show(words.noticesNoneRead);
    _toasts.showUndo(
      words.noticesCleared,
      () => unawaited(inbox.hide(gone, hidden: false)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final unread = ref.watch(unreadProvider).value;
    final lines = ref.watch(_linesProvider(_category)).value;
    return GamePage(
      title: words.titleNotifications,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      onRefresh: () => refreshAll(ref),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          if (ref.watch(hasAlertsCardProvider)) const AlertsCard(),
          ScrollPills<NotificationCategory?>(
            options: {
              null: words.allFilter,
              NotificationCategory.friends: words.titleFriends,
              NotificationCategory.games: words.noticeGames,
              NotificationCategory.rewards: words.noticeRewards,
              NotificationCategory.news: words.noticeNews,
            },
            counts: {null: unreadIn(unread), ...?unread},
            value: _category,
            onChanged: (category) => setState(() => _category = category),
          ),
          if (lines == null)
            const LoadingArea(height: 184)
          else if (lines.isEmpty)
            GameCard(
              child: StatePanel(
                icon: const GameIcon(GameIcons.bell),
                message: words.noticesNone,
              ),
            )
          else ...[
            FeltButtonRow([
              FeltButton(
                label: words.noticesReadAll,
                onPressed: () => unawaited(_readAll()),
              ),
              FeltButton(
                label: words.noticesClearRead,
                onPressed: () => unawaited(_clearRead()),
              ),
            ]),
            ..._days(words, lines),
          ],
        ],
      ),
    );
  }

  /// A card for each day.
  List<Widget> _days(AppLocalizations words, List<AppNotification> lines) {
    final now = ref.watch(servicesProvider).clock.now();
    final days = <String, List<AppNotification>>{};
    for (final line in lines) {
      (days[words.dayTitle(line.at, now)] ??= []).add(line);
    }
    return [
      for (final (at, MapEntry(key: day, value: lines)) in days.entries.indexed)
        GameCard(
          key: ValueKey(day),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x8,
            children: [
              SectionTitle(day),
              LongColumn(
                count: lines.length,
                spacing: Space.x8,
                builder: (_, at) =>
                    _Line(lines[at], now: now, key: ValueKey(lines[at].id)),
              ),
              if (at == days.length - 1)
                SmallNote(words.swipeNotices, textAlign: TextAlign.center),
            ],
          ),
        ),
    ];
  }
}

/// One line, which leads to what it is about.
class _Line extends ConsumerWidget {
  const _Line(this.line, {required this.now, super.key});

  final AppNotification line;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final inbox = ref.watch(servicesProvider).notifications;
    final notice = words.notice(line);
    void mark({required bool read}) =>
        unawaited(inbox.markRead([line.id], read: read));
    void open() {
      if (!line.read) mark(read: true);
      final path = line.path;
      final screen = path == null ? null : AppScreen.at(path);
      // One that is only news has nowhere to go.
      if (screen == null || screen == AppScreen.home) return;
      AppNavigation.of(context).open(path!);
    }

    return SwipeActions(
      start: [
        SwipeAction(
          label: line.read ? words.noticeMarkUnread : words.noticeMarkRead,
          icon: GameIcons.bell,
          tone: SwipeTone.blue,
          onSelected: () => mark(read: !line.read),
        ),
      ],
      end: [
        SwipeAction(
          label: words.deleteVerb,
          icon: GameIcons.swipeTrash,
          tone: SwipeTone.red,
          onSelected: () {
            unawaited(inbox.hide([line.id]));
            ref
                .read(toastsProvider.notifier)
                .showUndo(
                  words.noticeDeleted,
                  () => unawaited(inbox.hide([line.id], hidden: false)),
                );
          },
        ),
      ],
      child: NoticeRow(
        kind: switch (line.category) {
          NotificationCategory.friends => NoticeKind.friends,
          NotificationCategory.games => NoticeKind.games,
          NotificationCategory.rewards => NoticeKind.rewards,
          NotificationCategory.news => NoticeKind.news,
        },
        title: notice.title,
        body: notice.body,
        when: words.since(line.at, now),
        unreadLabel: line.read ? null : words.unread,
        onPressed: open,
      ),
    );
  }
}
