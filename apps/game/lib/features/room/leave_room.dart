import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Leaves the room with [code] and says so. False when it couldn't.
Future<bool> leaveRoom(
  BuildContext context,
  WidgetRef ref,
  String code, {
  bool close = false,
  String? said,
}) async {
  final words = AppLocalizations.of(context);
  final toasts = ref.read(toastsProvider.notifier);
  final result = await ref
      .read(roomProvider(code).notifier)
      .leave(close: close);
  if (result case Err(:final failure)) {
    toasts.showFailure(failure);
    return false;
  }
  toasts.show(said ?? (close ? words.roomClosed : words.youLeftRoom));
  return true;
}

/// The ways out of a room, each with a second tap to be sure. A host closes
/// it for everyone, or hands it over while [others] are there.
class LeaveRoom extends ConsumerStatefulWidget {
  const LeaveRoom(this.room, {required this.others, super.key});

  final Room room;
  final int others;

  @override
  ConsumerState<LeaveRoom> createState() => _LeaveRoomState();
}

class _LeaveRoomState extends ConsumerState<LeaveRoom> {
  bool _isLeaving = false;

  Future<void> _leave({required bool close}) async {
    setState(() => _isLeaving = true);
    final hasLeft = await leaveRoom(
      context,
      ref,
      widget.room.code,
      close: close,
    );
    if (!hasLeft && mounted) setState(() => _isLeaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    // A quick or ranked match has no host.
    final isHost =
        widget.room.kind == RoomKind.casual &&
        widget.room.hostId == ref.watch(accountProvider)?.id;
    final isNearby = ref.watch(roomLineProvider(widget.room.code)).isNearby;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x14,
      children: [
        // A table nearby is on the host's phone, so it can't be handed over.
        if (isHost && widget.others > 0 && !isNearby)
          ConfirmButton(
            label: words.leaveRoom,
            confirmLabel: words.tapAgainHand,
            kind: GameButtonKind.secondary,
            onConfirmed: () => unawaited(_leave(close: false)),
          ),
        ConfirmButton(
          label: isHost ? words.closeRoom : words.leaveRoom,
          confirmLabel: isHost ? words.tapAgainClose : words.tapAgainLeave,
          busyLabel: _isLeaving ? words.oneMoment : null,
          onConfirmed: () => unawaited(_leave(close: isHost)),
        ),
      ],
    );
  }
}
