import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/room/room_invite.dart';
import 'package:game_night/features/rooms/rooms_screen.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Set in [instantProvider] while [room] is being left.
Object leavingRoom(RoomSummary room) => (room.id, 'leaving');

/// What can be done with a room from the list: invite, leave or close it.
class RoomSwipes extends ConsumerWidget {
  const RoomSwipes(this.room, {required this.child, super.key});

  final RoomSummary room;
  final Widget child;

  Future<void> _go(
    BuildContext context,
    WidgetRef ref, {
    required bool close,
  }) async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final instant = ref.read(instantProvider.notifier);
    final list = ref.read(myRoomsProvider.notifier);
    final rooms = ref.read(servicesProvider).rooms;
    final isPlaying = room.status == RoomStatus.playing;
    final isHost = room.hostId == ref.read(accountProvider)?.id;
    final isSure = await showConfirmSheet(
      context,
      title: close
          ? words.deleteRoomTitle(room.name)
          : words.leaveRoomTitle(room.name),
      body: close
          ? room.players > 1
                ? words.deleteRoomOthers
                : words.deleteRoomAlone
          : isPlaying
          ? words.leaveRoomPlaying
          : isHost
          ? words.leaveRoomHost
          : words.leaveRoomGuest,
      action: close
          ? words.deleteRoom
          : isPlaying
          ? words.leaveTheGame
          : words.leaveRoom,
      cancel: words.cancel,
    );
    if (!isSure) return;
    final hasLeft = await instant.change(leavingRoom(room), true, () async {
      final result = await (close
          ? rooms.close(room.id)
          : rooms.leave(room.id));
      if (result.isOk) await list.refresh();
      return result;
    });
    if (hasLeft) toasts.show(close ? words.roomDeleted : words.youLeftRoom);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A tournament's rooms open and close by themselves.
    if (room.matchId != null) return child;
    final words = AppLocalizations.of(context);
    final isHost = room.hostId == ref.watch(accountProvider)?.id;
    final canClose = isHost && room.status != RoomStatus.playing;
    void go({required bool close}) =>
        unawaited(_go(context, ref, close: close));
    return SwipeActions(
      start: [
        if (room.status == RoomStatus.lobby)
          SwipeAction(
            label: words.inviteVerb,
            icon: GameIcons.swipeShare,
            tone: SwipeTone.blue,
            onSelected: () => unawaited(
              ref
                  .read(servicesProvider)
                  .sharing
                  .share(
                    inviteTextFor(
                      words,
                      game: room.game,
                      code: room.code,
                      name: room.name,
                    ),
                    title: room.name,
                    from: placeOf(context),
                  ),
            ),
          ),
      ],
      end: [
        if (canClose)
          SwipeAction(
            label: words.deleteVerb,
            icon: GameIcons.swipeTrash,
            tone: SwipeTone.red,
            onSelected: () => go(close: true),
          ),
        if (!canClose || room.players > 1)
          SwipeAction(
            label: words.leaveVerb,
            icon: GameIcons.swipeLeave,
            tone: canClose ? SwipeTone.gray : SwipeTone.red,
            onSelected: () => go(close: false),
          ),
      ],
      child: child,
    );
  }
}
