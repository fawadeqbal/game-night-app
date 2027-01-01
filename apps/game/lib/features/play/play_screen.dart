import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/play/leave_game_sheet.dart';
import 'package:game_night/features/play/play_clock.dart';
import 'package:game_night/features/play/play_frame.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_session.dart';
import 'package:game_night/features/play/scores_sheet.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/talk/talk_strip.dart';
import 'package:game_night/features/talk/watchers.dart';
import 'package:game_night/features/voice/voice_session.dart';
import 'package:game_night/features/voice/voice_strip.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A game in a room, from its first move to its last.
class PlayScreen extends ConsumerWidget {
  const PlayScreen(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(playProvider(code));
    final userId = ref.watch(accountProvider.select((account) => account?.id));
    if (view == null || userId == null) return const SizedBox.shrink();
    final session = ref.read(playProvider(code).notifier);
    final isPlayer = view.snapshot.player(userId) != null;
    final isInVoice = ref.watch(
      voiceProvider(code).select((voice) => voice.call != null),
    );
    return KeepAwake(
      child: PlayClock(
        view: view,
        isMine: view.isTurnOf(userId),
        builder: (context, clock) {
          final words = AppLocalizations.of(context);
          final table = PlayTable(
            view: view,
            userId: userId,
            clock: clock,
            onPlay: ([move]) => unawaited(session.play(move)),
            onReroll: () => unawaited(_reroll(context, ref)),
            reroll: _rerollOf(ref, view.room),
            onSettle: playGames[view.room.game] is SettledGame && view.isPlaying
                ? (what) => unawaited(session.settle(what))
                : null,
            onCutIn: playGames[view.room.game] is CutInGame && isPlayer
                ? (move) => unawaited(session.cutIn(move))
                : null,
            aim: session.aim,
            onAim: session.sendAim,
          );
          return PlayFrame(
            table: table,
            title: view.room.name,
            place: words.roomOf(code),
            strip: RoomStrip(
              start: [
                if (isPlayer || view.room.matchId != null) ChatButton(code),
                WatchersButton(code),
                VoiceStrip(code, showLabel: false),
              ],
              middle: TalkPops(code),
              end: [
                // Voice needs the room. The menu has it too.
                if (!isInVoice) const SoundSwitch(),
                EmoteButton(code),
              ],
            ),
            onLeave: isPlayer
                ? () => unawaited(showLeaveGameSheet(context, code))
                : AppNavigation.of(context).back,
            onScores: () =>
                unawaited(showScoresSheet(context, playProvider(code))),
            onSkip: _canSkip(table)
                ? () => unawaited(
                    ref
                        .read(roomLineProvider(code))
                        .moves
                        .skipTurn(view.room.id),
                  )
                : null,
          );
        },
      ),
    );
  }

  /// With a timer nobody has to wait for someone who is away.
  bool _canSkip(PlayTable table) {
    final room = table.view.room;
    return room.hostId == table.userId &&
        !table.isMyTurn &&
        room.matchId == null &&
        room.rules.timer == 0;
  }

  /// Only for a finished roll of your own that isn't the last one, and never
  /// in ranked or a super over.
  RerollPrice? _rerollOf(WidgetRef ref, Room room) {
    final view = ref.watch(playProvider(code));
    final rules = room.rules;
    if (view == null || rules is! DoubleSixRules) return null;
    if (view.rerolls >= rules.rerolls || room.kind == RoomKind.ranked) {
      return null;
    }
    final player = view.snapshot.turnPlayer;
    final results = (player?.state['results'] as List?)?.length ?? 0;
    final isBetween = results > 0 && results < rules.results;
    if (!isBetween || room.state['chain'] != null || room.state['so'] != null) {
      return null;
    }
    final tickets = ref.watch(
      progressProvider.select((p) => p.value?.value.items['dice_reroll'] ?? 0),
    );
    return tickets > 0
        ? (amount: tickets, isTicket: true)
        : (amount: RuleChoices.rerollGems, isTicket: false);
  }

  Future<void> _reroll(BuildContext context, WidgetRef ref) async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final progress = ref.read(progressProvider).value?.value;
    final tickets = progress?.items['dice_reroll'] ?? 0;
    const price = RuleChoices.rerollGems;
    if (progress != null && tickets == 0 && progress.balance.gems < price) {
      return toasts.show(words.rerollTooDear('$price'), ToastKind.error);
    }
    final gone = await ref.read(playProvider(code).notifier).reroll();
    if (gone != null) toasts.show(words.rerolled('$gone'));
  }
}
