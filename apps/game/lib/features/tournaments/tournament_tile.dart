import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/leaving.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/alerts/alerts_sheet.dart';
import 'package:game_night/features/tournaments/cup_parts.dart';
import 'package:game_night/features/tournaments/tournament_copies.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What a friend gets to read, with the link into [cup].
String cupInviteText(AppLocalizations words, Tournament cup) =>
    words.cupInviteText(
      words.gameName(cup.game),
      InviteLink.tournament(cup.code ?? ''),
      cup.name,
    );

/// What to ask before leaving [cup], or deleting it as its organiser.
LeaveWords cupLeaveWords(
  AppLocalizations words,
  Tournament cup, {
  required bool isHost,
}) => isHost
    ? (
        title: words.cupDeleteTitle(cup.name),
        body: switch (cup.status) {
          TournamentStatus.registration => words.cupDeleteSignUp,
          TournamentStatus.playing => words.cupDeletePlaying,
          TournamentStatus.finished => words.cupDeleteFinished,
        },
        action: words.cupDelete,
        done: words.cupDeleted,
      )
    : (
        title: words.cupLeaveTitle(cup.name),
        body: words.cupLeaveNote,
        action: words.cupLeave,
        done: words.cupLeft,
      );

/// A tournament in the list, with what a swipe does.
class TournamentTile extends ConsumerWidget {
  const TournamentTile(this.cup, {super.key});

  final TournamentSummary cup;

  Tournament get _cup => cup.tournament;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final me = ref.watch(accountProvider)?.id;
    final isHost = _cup.hostId == me;
    final isSignUp = _cup.status == TournamentStatus.registration;
    final code = _cup.code;
    final card = _card(context, words, me: me);
    if (!cup.joined) return card;
    return SwipeActions(
      radius: 20,
      start: [
        if (isSignUp && code != null)
          inviteSwipe(
            context,
            ref,
            text: cupInviteText(words, _cup),
            title: _cup.name,
          ),
      ],
      end: [
        if (isHost || isSignUp)
          SwipeAction(
            label: isHost ? words.deleteVerb : words.leaveVerb,
            icon: isHost ? GameIcons.swipeTrash : GameIcons.swipeLeave,
            tone: SwipeTone.red,
            onSelected: () => unawaited(
              askToLeave(
                context,
                ref,
                id: _cup.id,
                words: cupLeaveWords(words, _cup, isHost: isHost),
                leave: () =>
                    ref.read(servicesProvider).tournaments.leave(_cup.id),
                refresh: ref.read(myCupsProvider.notifier).refresh,
              ),
            ),
          ),
      ],
      child: card,
    );
  }

  Widget _card(
    BuildContext context,
    AppLocalizations words, {
    required String? me,
  }) {
    final isSignUp = _cup.status == TournamentStatus.registration;
    final isOver = _cup.status == TournamentStatus.finished;
    final isWon = isOver && _cup.championId != null && _cup.championId == me;
    void open() =>
        AppNavigation.of(context)
            .open(AppScreen.tournament.location(_cup.code ?? _cup.id));
    return TournamentCard(
      picture: GameArt(_cup.game.look),
      mood: isWon
          ? CupMood.won
          : switch (_cup.status) {
              TournamentStatus.registration => CupMood.signUp,
              TournamentStatus.playing => CupMood.live,
              TournamentStatus.finished => CupMood.finished,
            },
      tags: [
        cupStatusTag(words, _cup.status),
        if (cup.isMyTurn)
          CupTag(words.cupYourMatch, look: CupTagLook.organiser),
        if (cup.joined) ...[
          if (_cup.isPublic && !isOver)
            CupTag(words.publicRoom, look: CupTagLook.public),
          if (_cup.hostId == me)
            CupTag(words.cupOrganiser, look: CupTagLook.organiser)
          else if (cup.outInRound != null && !isOver)
            CupTag(words.cupKnockedOut)
          else if (!isOver && !cup.isMyTurn)
            CupTag(words.cupPlaying),
          if (_cup.fee > 0)
            CupTag.coins(
              CoinText(
                CoinText.amount(
                  _cup.pot > 0 ? _cup.pot : _cup.fee * cup.players,
                ),
                coinSize: 13,
              ),
            ),
        ] else if (_cup.fee > 0)
          CupTag.coins(
            CoinText(words.cupEntry(CoinText.amount(_cup.fee)), coinSize: 13),
          )
        else
          CupTag(words.free),
      ],
      name: _cup.name,
      facts: [
        (null, words.gameName(_cup.game)),
        (GameIcons.cupBracket, words.cupFormatName(_cup.format)),
        (
          GameIcons.cupUsers,
          isSignUp ? '${cup.players}/${_cup.maxPlayers}' : '${cup.players}',
        ),
      ],
      full: isSignUp ? cup.players / _cup.maxPlayers : null,
      note: !cup.joined
          ? words.cupBy(cup.hostName ?? words.aFriend)
          : switch (_cup.status) {
              TournamentStatus.registration => [
                words.cupJoined('${cup.players}', '${_cup.maxPlayers}'),
                if (_cup.startsAt == null) words.cupWaitsForDraw,
              ].join(' · '),
              TournamentStatus.playing => [
                if (cup.liveRound case final round?)
                  words.stageTitle(
                    MatchStage(
                      tournament: _cup.name,
                      format: _cup.format,
                      round: round,
                      rounds: _cup.rounds ?? round,
                    ),
                  ),
                words.playersCount(cup.players),
              ].join(' · '),
              TournamentStatus.finished =>
                isWon
                    ? words.cupYouWon
                    : _cup.championName ?? words.cupNoChampion,
            },
      action: !cup.joined ? _JoinCup(_cup, onOpen: open) : null,
      onPressed: open,
    );
  }
}

/// Straight in when it is free. What costs coins is shown first.
class _JoinCup extends ConsumerStatefulWidget {
  const _JoinCup(this.cup, {required this.onOpen});

  final Tournament cup;
  final VoidCallback onOpen;

  @override
  ConsumerState<_JoinCup> createState() => _JoinCupState();
}

class _JoinCupState extends ConsumerState<_JoinCup> {
  bool _isBusy = false;

  Future<void> _join() async {
    setState(() => _isBusy = true);
    final toasts = ref.read(toastsProvider.notifier);
    final open = ref.read(openCupsProvider.notifier);
    final navigator = Navigator.of(context);
    final result = await ref
        .read(servicesProvider)
        .tournaments
        .join(widget.cup.code!);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (result case Err(:final failure)) {
      toasts.showFailure(failure);
      // It filled up or began, so look again.
      return unawaited(open.refresh());
    }
    widget.onOpen();
    // Over the tournament, which opens first.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => offerAlerts(navigator, isForMatch: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return RowButton(
      label: words.join,
      spokenLabel: words.joinThisRoom(widget.cup.name),
      isAccent: true,
      isBusy: _isBusy,
      onPressed: widget.cup.fee == 0 ? () => unawaited(_join()) : widget.onOpen,
    );
  }
}
