import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/talking.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_settings_sheet.dart';
import 'package:game_night/features/play/settle_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The frame every game is played in, online or on this phone alone.
class PlayFrame extends ConsumerWidget {
  const PlayFrame({
    required this.table,
    required this.title,
    required this.place,
    required this.strip,
    required this.onLeave,
    this.onScores,
    this.foot,
    this.isBare = false,
    this.hasTalk = true,
    this.onSkip,
    super.key,
  });

  final PlayTable table;
  final String title;

  /// After the rules, such as the room's code.
  final String place;
  final RoomStrip strip;

  /// Asks before the player goes.
  final VoidCallback onLeave;
  final VoidCallback? onScores;

  /// Takes the place of what the game has in the bottom bar.
  final Widget? foot;

  /// Nothing to press and nothing about this player, for a video of the game.
  final bool isBare;

  /// There are others to chat with.
  final bool hasTalk;

  /// Ends the turn of someone who is away. Null when nobody has to.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final room = table.view.room;
    final game = playGames[room.game]!;
    final gap = game.backdropColor(GameColors.of(context));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : onLeave(),
      child: GameFrame(
        background: game.backdrop,
        bar: GameBar(
          title: title,
          subtitle: '${game.titleOf(room.rules, words)} · $place',
          leading: isBare
              ? null
              : GameBarButton(
                  label: words.backToMenu,
                  icon: const GameIcon(GameIcons.GBACK, flips: true),
                  onPressed: onLeave,
                ),
          trailing: isBare
              ? null
              : GameBarButton(
                  label: words.settings,
                  icon: const GameIcon(GameIcons.GEAR),
                  onPressed: () => unawaited(
                    showPlaySettingsSheet(
                      context,
                      rules: room.rules,
                      onLeave: onLeave,
                      hasTalk: hasTalk,
                    ),
                  ),
                ),
        ),
        chips: isBare
            ? Row(children: [?game.chip(table)])
            : _Chips(
                game.chip(table),
                pot: room.matchId == null && !table.isReplay ? room.pot : 0,
              ),
        players: PlayerStrip(
          seats: [
            for (final player in table.view.snapshot.players)
              _seat(ref, game, player, words, gap: gap),
          ],
        ),
        room: isBare ? const SizedBox.shrink() : strip,
        board: _Board(table, game),
        boardToEdges: game.boardToEdges,
        hud: foot != null
            ? GameHud.whole(foot!)
            : GameHud(
                left: game.left(table),
                center: game.center(table),
                right: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onSkip case final onSkip?)
                      GameBarButton(
                        label: words.skipTurn,
                        showLabel: true,
                        inHud: true,
                        onPressed: onSkip,
                      ),
                    if (table.onSettle != null)
                      GameBarButton(
                        label: words.endGame,
                        icon: const GameIcon(GameIcons.playFlag),
                        inHud: true,
                        onPressed: () =>
                            unawaited(showSettleSheet(context, table)),
                      ),
                    if (onScores != null)
                      GameBarButton(
                        label: words.scores,
                        icon: const GameIcon(GameIcons.trophy),
                        inHud: true,
                        onPressed: onScores,
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  SeatInfo _seat(
    WidgetRef ref,
    PlayGame game,
    RoomPlayer player,
    AppLocalizations words, {
    required Color gap,
  }) {
    final note = game.seat(table, player, words);
    return SeatInfo(
      name: table.isMe(player) ? words.you : player.name,
      initialOf: player.name,
      color: PlayerAvatar.seatColor(player.seat),
      image: ref.watch(playerPhotoProvider(player.userId)),
      isTalking: ref.watch(
        talkingProvider.select((talking) => talking.contains(player.userId)),
      ),
      line: note.line,
      progress: note.progress,
      marker: note.marker,
      gap: gap,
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

/// The board, with a question from the other player over its foot.
class _Board extends ConsumerStatefulWidget {
  const _Board(this.table, this.game);

  final PlayTable table;
  final PlayGame game;

  @override
  ConsumerState<_Board> createState() => _BoardState();
}

class _BoardState extends ConsumerState<_Board> {
  /// Whoever offered a draw hears it when the answer is no.
  @override
  void didUpdateWidget(_Board old) {
    super.didUpdateWidget(old);
    final table = widget.table;
    final before = old.table.view.room;
    final now = table.view.room;
    final offered = old.table.drawOfferedBy;
    if (offered == null ||
        !table.isMe(offered) ||
        table.drawOfferedBy != null) {
      return;
    }
    if (now.status != RoomStatus.playing || now.round != before.round) return;
    final other = table.view.snapshot.players.firstWhere(
      (player) => player.seat != offered.seat,
    );
    final text = AppLocalizations.of(context).drawRefused(other.name);
    // Not while building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(toastsProvider.notifier).show(text, ToastKind.info);
    });
  }

  @override
  Widget build(BuildContext context) {
    final _Board(:table, :game) = widget;
    final asks = table.drawOfferedBy;
    final onSettle = table.onSettle;
    return Stack(
      fit: StackFit.expand,
      children: [
        game.board(table),
        if (asks != null && onSettle != null && !table.isMe(asks))
          Align(
            alignment: Alignment.bottomCenter,
            child: DrawQuestion(asks.name, onAnswer: onSettle),
          ),
      ],
    );
  }
}

/// What the player has, and what the game wants to be seen.
class _Chips extends ConsumerWidget {
  const _Chips(this.game, {required this.pot});

  final Widget? game;

  /// Zero when nobody put coins in.
  final int pot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final balance = ref.watch(progressProvider).value?.value.balance;
    return Row(
      spacing: Space.x6,
      children: [
        if (balance != null) ...[
          AmountChip(
            amount: balance.coins,
            isSmall: true,
            spokenLabel: '${balance.coins} ${words.rewardCoins}',
          ),
          AmountChip(
            amount: balance.gems,
            kind: AmountChipKind.gems,
            isSmall: true,
            spokenLabel: '${balance.gems} ${words.rewardGems}',
          ),
        ],
        if (pot > 0) PotPill(coins: pot, label: words.pot),
        if (game case final game?) Flexible(child: game),
      ],
    );
  }
}

/// Turns the game's sound on and off without leaving the board.
class SoundSwitch extends ConsumerWidget {
  const SoundSwitch({this.showLabel = false, super.key});

  final bool showLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final isOn = ref.watch(soundProvider);
    return RoomStripButton(
      icon: GameIcons.NOTE,
      label: switch ((showLabel, isOn)) {
        (true, true) => words.soundOn,
        (true, false) => words.soundOff,
        (false, true) => words.gameSoundOn,
        (false, false) => words.gameSoundOff,
      },
      showLabel: showLabel,
      isOff: !isOn,
      onPressed: () => chooseSound(ref, isOn: !isOn),
    );
  }
}

/// The same for its vibration.
class VibrationSwitch extends ConsumerWidget {
  const VibrationSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final isOn = ref.watch(vibrationProvider);
    return RoomStripButton(
      icon: GameIcons.VIB,
      label: isOn ? words.vibrationOn : words.vibrationOff,
      showLabel: true,
      isOff: !isOn,
      onPressed: () {
        chooseVibration(ref, isOn: !isOn);
      },
    );
  }
}
