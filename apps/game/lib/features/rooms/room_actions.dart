import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/leaving.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/room/room_invite.dart';
import 'package:game_night/features/rooms/rooms_screen.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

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
    final isPlaying = room.status == RoomStatus.playing;
    final isHost = room.hostId == ref.read(accountProvider)?.id;
    final rooms = ref.read(servicesProvider).rooms;
    final list = ref.read(myRoomsProvider.notifier);
    await askToLeave(
      context,
      ref,
      id: room.id,
      words: close
          ? (
              title: words.deleteRoomTitle(room.name),
              body: room.players > 1
                  ? words.deleteRoomOthers
                  : words.deleteRoomAlone,
              action: words.deleteRoom,
              done: words.roomDeleted,
            )
          : (
              title: words.leaveRoomTitle(room.name),
              body: isPlaying
                  ? words.leaveRoomPlaying
                  : isHost
                  ? words.leaveRoomHost
                  : words.leaveRoomGuest,
              action: isPlaying ? words.leaveTheGame : words.leaveRoom,
              done: words.youLeftRoom,
            ),
      leave: () => close ? rooms.close(room.id) : rooms.leave(room.id),
      refresh: list.refresh,
    );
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
          inviteSwipe(
            context,
            ref,
            text: inviteTextFor(
              words,
              game: room.game,
              code: room.code,
              name: room.name,
            ),
            title: room.name,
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
