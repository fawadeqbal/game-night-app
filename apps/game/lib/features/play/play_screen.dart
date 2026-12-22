import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/play/leave_game_sheet.dart';
import 'package:game_night/features/play/play_clock.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_session.dart';
import 'package:game_night/features/play/play_settings_sheet.dart';
import 'package:game_night/features/play/scores_sheet.dart';
import 'package:game_night/features/talk/talk_strip.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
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
    return KeepAwake(
      child: PlayClock(
        view: view,
        isMine: view.isTurnOf(userId),
        builder: (context, clock) => _PlayFrame(
          code,
          PlayTable(
            view: view,
            userId: userId,
            clock: clock,
            onPlay: ([move]) => unawaited(session.play(move)),
            onReroll: () => unawaited(_reroll(context, ref)),
            reroll: _rerollOf(ref, view.room),
          ),
        ),
      ),
    );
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

/// The frame every game is played in.
class _PlayFrame extends ConsumerWidget {
  const _PlayFrame(this.code, this.table);

  final String code;
  final PlayTable table;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final room = table.view.room;
    final game = playGames[room.game]!;
    void leave() => unawaited(showLeaveGameSheet(context, code));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : leave(),
      child: GameFrame(
        bar: GameBar(
          title: room.name,
          subtitle: '${words.rulesLine(room.rules)} · ${words.roomOf(code)}',
          leading: GameBarButton(
            label: words.backToMenu,
            icon: const GameIcon(GameIcons.GBACK, flips: true),
            onPressed: leave,
          ),
          trailing: GameBarButton(
            label: words.settings,
            icon: const GameIcon(GameIcons.GEAR),
            onPressed: () =>
                unawaited(showPlaySettingsSheet(context, onLeave: leave)),
          ),
        ),
        chips: const _Wallet(),
        players: PlayerStrip(
          seats: [
            for (final player in table.view.snapshot.players)
              _seat(ref, game, player, words),
          ],
        ),
        room: RoomStrip(
          start: [ChatButton(code)],
          middle: TalkPops(code),
          end: [const _SoundSwitch(), EmoteButton(code)],
        ),
        board: game.board(table),
        hud: GameHud(
          left: game.left(table),
          center: game.center(table),
          right: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_canSkip)
                GameBarButton(
                  label: words.skipTurn,
                  showLabel: true,
                  inHud: true,
                  onPressed: () => unawaited(
                    ref.read(servicesProvider).moves.skipTurn(room.id),
                  ),
                ),
              GameBarButton(
                label: words.scores,
                icon: const GameIcon(GameIcons.trophy),
                inHud: true,
                onPressed: () => unawaited(showScoresSheet(context, code)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// With a timer nobody has to wait for someone who is away.
  bool get _canSkip {
    final room = table.view.room;
    return room.hostId == table.userId &&
        !table.isMyTurn &&
        room.matchId == null &&
        room.rules.timer == 0;
  }

  SeatInfo _seat(
    WidgetRef ref,
    PlayGame game,
    RoomPlayer player,
    AppLocalizations words,
  ) {
    final note = game.seat(table, player, words);
    return SeatInfo(
      name: table.isMe(player) ? words.you : player.name,
      initialOf: player.name,
      color: PlayerAvatar.seatColor(player.seat),
      image: ref.watch(playerPhotoProvider(player.userId)),
      line: note.line,
      progress: note.progress,
      me: table.isMe(player),
      state: switch (note.look) {
        SeatLook.waiting => SeatState.waiting,
        SeatLook.active => SeatState.active,
        SeatLook.done => SeatState.done,
        SeatLook.out => SeatState.out,
      },
    );
  }
}

class _Wallet extends ConsumerWidget {
  const _Wallet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(progressProvider).value?.value.balance;
    if (balance == null) return const SizedBox.shrink();
    return Row(
      spacing: Space.x6,
      children: [
        AmountChip(amount: balance.coins, isSmall: true),
        AmountChip(
          amount: balance.gems,
          kind: AmountChipKind.gems,
          isSmall: true,
        ),
      ],
    );
  }
}

class _SoundSwitch extends ConsumerWidget {
  const _SoundSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final isOn = ref.watch(soundProvider);
    return RoomStripButton(
      icon: GameIcons.NOTE,
      label: isOn ? words.gameSoundOn : words.gameSoundOff,
      isOff: !isOn,
      onPressed: () => ref.read(soundProvider.notifier).choose(isOn: !isOn),
    );
  }
}
