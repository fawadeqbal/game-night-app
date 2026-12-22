import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Who watches a room without playing, this player last.
final watchersProvider = NotifierProvider.autoDispose
    .family<Watchers, List<RoomWatcher>, String>(Watchers.new);

final class Watchers extends Notifier<List<RoomWatcher>> {
  Watchers(this.code);

  final String code;

  @override
  List<RoomWatcher> build() {
    final updates = ref.watch(roomProvider(code).notifier).updates.listen((
      update,
    ) {
      if (update case RoomWatchersChanged(:final watchers)) {
        state = _sorted(watchers);
      }
    });
    ref.onDispose(() => unawaited(updates.cancel()));
    return _sorted(const []);
  }

  /// This player is known to watch before the others hear about it.
  List<RoomWatcher> _sorted(List<RoomWatcher> watchers) {
    final me = ref.read(accountProvider);
    final others = [
      for (final watcher in watchers)
        if (watcher.userId != me?.id) watcher,
    ]..sort((a, b) => a.name.compareTo(b.name));
    final isWatching = !ref.read(isPlayerProvider(code));
    return [
      ...others,
      if (me != null && isWatching) RoomWatcher(userId: me.id, name: me.name),
    ];
  }
}

/// How many watch, while someone does. It opens who they are.
class WatchersButton extends ConsumerWidget {
  const WatchersButton(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(watchersProvider(code).select((all) => all.length));
    if (count == 0) return const SizedBox.shrink();
    return RoomStripButton(
      icon: GameIcons.eye,
      label: AppLocalizations.of(context).watchersCount(count),
      count: count,
      onPressed: () => unawaited(
        showGameSheet(context, builder: (_) => _WatchersSheet(code)),
      ),
    );
  }
}

class _WatchersSheet extends ConsumerWidget {
  const _WatchersSheet(this.code);

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final watchers = ref.watch(watchersProvider(code));
    final me = ref.watch(accountProvider)?.id;
    return GameSheet(
      title: words.watchingNow,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(words.watchersCount(watchers.length)),
          for (final watcher in watchers)
            PlayerRow(
              avatar: PlayerAvatar(
                userId: watcher.userId,
                name: watcher.name,
                size: 36,
              ),
              name: watcher.userId == me ? words.you : watcher.name,
            ),
        ],
      ),
    );
  }
}
