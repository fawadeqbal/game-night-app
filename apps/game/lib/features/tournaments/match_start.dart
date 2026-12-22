import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Who is ready for the match in the room with a code, with this player's own
/// yes at once.
final matchReadyProvider = Provider.autoDispose.family<Set<String>, String>((
  ref,
  code,
) {
  final room = ref.watch(roomProvider(code)).snapshot?.room;
  final me = ref.watch(accountProvider)?.id;
  final ready = room?.ready ?? const <String>{};
  final isReady = ref.watch(
    instantProvider.of((code, 'match ready'), ready.contains(me)),
  );
  return {...ready, if (isReady && me != null) me};
});

/// Both players press it, for the first game and for a replay. Someone who
/// watches reads who is awaited.
class MatchStartDock extends ConsumerWidget {
  const MatchStartDock(this.snapshot, {required this.label, super.key});

  final RoomSnapshot snapshot;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final me = ref.watch(accountProvider)?.id ?? '';
    final code = snapshot.room.code;
    final ready = ref.watch(matchReadyProvider(code));
    final players = snapshot.players;
    if (snapshot.player(me) == null) {
      final waits = players.where((p) => !ready.contains(p.userId)).toList();
      final first = players.where((p) => ready.contains(p.userId)).firstOrNull;
      return ActionDock(
        note: words.matchYouWatch,
        child: WaitingStrip(switch (waits) {
          [final a, final b] => words.matchWaitsBoth(a.name, b.name),
          [final other] when first != null => words.matchWaitsOne(
            first.name,
            other.name,
          ),
          _ => words.starting,
        }),
      );
    }
    final other = players.where((p) => p.userId != me).firstOrNull;
    final name = other?.name ?? words.someone;
    if (ready.contains(me)) {
      return ActionDock(
        child: WaitingStrip(
          ready.contains(other?.userId)
              ? words.starting
              : words.matchYouReady(name),
        ),
      );
    }
    return ActionDock(
      note: ready.contains(other?.userId)
          ? words.matchOtherReady(name)
          : words.matchBothPress,
      child: GameButton(
        label: label,
        kind: GameButtonKind.gold,
        onPressed: () => unawaited(
          ref
              .read(instantProvider.notifier)
              .change(
                (code, 'match ready'),
                true,
                () => ref
                    .read(roomProvider(code).notifier)
                    .ask((rooms, id) => rooms.start(id)),
              ),
        ),
      ),
    );
  }
}
