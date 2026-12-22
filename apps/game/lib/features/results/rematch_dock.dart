import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/results/after_actions.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/features/room/leave_room.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Playing again: asking for it, answering, and who is in. It stays at the
/// bottom, so someone's ask is never missed.
class RematchDock extends ConsumerStatefulWidget {
  const RematchDock(this.result, {required this.userId, super.key});

  final GameResult result;
  final String userId;

  @override
  ConsumerState<RematchDock> createState() => _RematchDockState();
}

class _RematchDockState extends ConsumerState<RematchDock> with Submitting {
  Room get _room => widget.result.room;

  Rematch _read(RoomSnapshot snapshot) => Rematch(
    snapshot,
    userId: widget.userId,
    bots: ref.watch(botsProvider).value ?? const RoomBots(),
  );

  Future<void> _ask<T>(
    Future<Result<T>> Function(RoomsRepository rooms, String id) action,
  ) async {
    final toasts = ref.read(toastsProvider.notifier);
    await submit(
      () => ref.read(roomProvider(_room.code).notifier).ask(action),
      handles: (failure) {
        toasts.showFailure(failure);
        return true;
      },
    );
    if (problem case final problem?) toasts.show(problem, ToastKind.error);
  }

  void _playAgain() => unawaited(_ask((rooms, id) => rooms.rematch(id)));
  void _openLobby() => unawaited(_ask((rooms, id) => rooms.reopen(id)));

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(roomProvider(_room.code)).snapshot;
    if (snapshot == null) return const SizedBox.shrink();
    ref.listen(roomProvider(_room.code).select((r) => r.snapshot), (old, now) {
      if (old == null || now == null) return;
      final isNews =
          _read(old).step == RematchStep.open &&
          _read(now).step == RematchStep.asked;
      if (isNews) ref.read(buzzProvider)(BuzzKind.medium);
    });
    final words = AppLocalizations.of(context);
    final rematch = _read(snapshot);
    return switch (rematch.step) {
      RematchStep.alone => _alone(words),
      RematchStep.open => _open(words, rematch),
      RematchStep.asked => _asked(words, rematch),
      RematchStep.waiting => _waiting(words, rematch),
    };
  }

  String _first(AppLocalizations words, Iterable<RoomPlayer> players) =>
      words.listed(players.map((p) => firstNameOf(p.name)));

  Widget _alone(AppLocalizations words) {
    final navigation = AppNavigation.of(context);
    final isFriendly = _room.kind == RoomKind.casual;
    final isHost = isFriendly && _room.hostId == widget.userId;
    return ActionDock(
      note: isHost
          ? words.noRematchInvite
          : isFriendly
          ? words.noRematch
          : words.noRematchQuick,
      child: DockButton(
        label: isHost
            ? words.inviteFriends
            : isFriendly
            ? words.goHome
            : words.newMatch,
        busyLabel: isBusy ? words.oneMoment : null,
        onPressed: isHost
            ? _openLobby
            : isFriendly
            ? navigation.home
            : () => navigation.replace(newMatchOf(_room)),
      ),
    );
  }

  Widget _open(AppLocalizations words, Rematch rematch) {
    final people = rematch.people;
    return ActionDock(
      note: words.rematchAsks(
        people.length,
        _first(words, people.isEmpty ? rematch.others : people),
      ),
      child: DockButton(
        label: words.rematch,
        busyLabel: isBusy ? words.oneMoment : null,
        onPressed: _playAgain,
      ),
    );
  }

  Widget _asked(AppLocalizations words, Rematch rematch) {
    final undecided = rematch.undecided;
    return ActionDock(
      note: undecided.isEmpty
          ? words.rematchReady
          : words.rematchNeedsMore(_first(words, undecided)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              words.rematchWanted(
                rematch.askers.length,
                _first(words, rematch.askers),
              ),
              textAlign: TextAlign.center,
              style: GameType.display(FontSizes.h2)
                  .copyWith(color: GameColors.of(context).ink),
            ),
          ),
          if (rematch.people.length > 1) _roster(words, rematch),
          Row(
            spacing: Space.x10,
            children: [
              Expanded(
                flex: 2,
                child: ConfirmButton(
                  label: words.noThanks,
                  confirmLabel: words.tapAgainLeave,
                  kind: GameButtonKind.secondary,
                  onConfirmed: () => unawaited(
                    leaveRoom(
                      context,
                      ref,
                      _room.code,
                      said: words.rematchDeclined,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: DockButton(
                  label: words.accept,
                  busyLabel: isBusy ? words.oneMoment : null,
                  onPressed: _playAgain,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _waiting(AppLocalizations words, Rematch rematch) => ActionDock(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x12,
      children: [
        _roster(words, rematch),
        WaitingStrip(
          rematch.undecided.isEmpty
              ? words.starting
              : words.rematchWaiting(_first(words, rematch.undecided)),
        ),
      ],
    ),
  );

  Widget _roster(AppLocalizations words, Rematch rematch) => RematchRoster([
    for (final player in rematch.here)
      RematchFace(
        avatar: PlayerAvatar(
          userId: player.userId,
          name: player.name,
          seat: player.seat,
          size: RematchFace.avatarSize,
        ),
        name: player.userId == widget.userId
            ? words.you
            : firstNameOf(player.name),
        isIn: rematch.isIn(player),
        label: rematch.isIn(player)
            ? words.rematchIsIn(player.name)
            : words.rematchUndecided(player.name),
      ),
  ]);
}
