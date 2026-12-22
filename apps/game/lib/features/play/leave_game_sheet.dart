import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/play/play_session.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Asks before anyone leaves a game that is going on. Going home and coming
/// back costs nothing; giving up does.
Future<void> showLeaveGameSheet(BuildContext context, String code) =>
    showGameSheet(context, builder: (_) => _LeaveGame(code));

class _LeaveGame extends ConsumerStatefulWidget {
  const _LeaveGame(this.code);

  final String code;

  @override
  ConsumerState<_LeaveGame> createState() => _LeaveGameState();
}

class _LeaveGameState extends ConsumerState<_LeaveGame> {
  bool _isLeaving = false;

  RoomSession get _session => ref.read(roomProvider(widget.code).notifier);

  void _goHome() {
    final navigation = AppNavigation.of(context);
    Navigator.of(context).pop();
    navigation.home();
  }

  Future<void> _giveUp({required bool isDuel}) async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    setState(() => _isLeaving = true);
    final result = await _session.ask((rooms, id) => rooms.forfeit(id));
    if (!mounted) return;
    if (result.failureOrNull case final failure?) {
      Navigator.of(context).pop();
      return toasts.showFailure(failure);
    }
    _goHome();
    toasts.show(isDuel ? words.youForfeited : words.youLeftGame);
  }

  void _remove(RoomPlayer player) {
    Navigator.of(context).pop();
    unawaited(_session.ask((rooms, id) => rooms.kick(id, player.userId)));
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final userId = ref.watch(accountProvider.select((account) => account?.id));
    final view = ref.watch(playProvider(widget.code));
    if (view == null) return const SizedBox.shrink();
    final room = view.room;
    final others = [
      for (final player in view.snapshot.players)
        if (!player.forfeited && player.userId != userId) player,
    ];
    final isDuel = others.length <= 1;
    final canRemove =
        room.hostId == userId &&
        room.kind == RoomKind.casual &&
        room.matchId == null;
    return GameSheet(
      title: words.leaveGameTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(
            others.isEmpty
                ? words.leaveForGood
                : isDuel
                ? words.leaveIsForfeit(others.single.name)
                : words.leaveOthersPlay,
          ),
          if (others.isNotEmpty && room.pot > 0 && room.matchId == null)
            Lead(words.leaveLosesEntry(formatFull(room.stake))),
          if (canRemove)
            for (final player in others)
              if (player.isAway)
                GameButton(
                  label: words.removeAway(player.name),
                  kind: GameButtonKind.soft,
                  onPressed: () => _remove(player),
                ),
          GameButton(
            label: words.keepPlaying,
            kind: GameButtonKind.gold,
            onPressed: Navigator.of(context).pop,
          ),
          GameButton(
            label: words.goHomeGameOn,
            kind: GameButtonKind.soft,
            onPressed: _goHome,
          ),
          SmallNote(words.goHomeNote),
          ConfirmButton(
            label: isDuel ? words.forfeit : words.leaveGame,
            confirmLabel: isDuel ? words.tapAgainForfeit : words.tapAgainLeave,
            kind: GameButtonKind.danger,
            busyLabel: _isLeaving ? words.leavingGame : null,
            onConfirmed: () => unawaited(_giveUp(isDuel: isDuel)),
          ),
        ],
      ),
    );
  }
}
