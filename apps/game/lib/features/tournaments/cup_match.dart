import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/tournaments/cup_parts.dart';
import 'package:game_night/features/tournaments/cup_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A match of the tournament with [code], in the bracket or in a matchday.
class CupMatch extends ConsumerWidget {
  const CupMatch(this.code, this.cup, this.match, {super.key});

  final String code;
  final TournamentDetail cup;
  final TournamentMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final me = ref.watch(accountProvider)?.id ?? '';
    final isMine = match.has(me);
    final (status, tone) = switch (match.status) {
      MatchStatus.waiting => (words.cupStWaiting, MatchTone.plain),
      MatchStatus.ready when isMine => (words.cupYourMatch, MatchTone.mine),
      MatchStatus.ready => (words.cupStReady, MatchTone.ready),
      MatchStatus.playing when match.canWatch(me) => (
        words.cupWatchLive,
        MatchTone.live,
      ),
      MatchStatus.playing when match.replays > 0 => (
        words.cupStReplay,
        MatchTone.live,
      ),
      MatchStatus.playing => (words.cupLive, MatchTone.live),
      MatchStatus.done when match.walkover => (
        words.cupStWalkover,
        MatchTone.plain,
      ),
      MatchStatus.done when match.winnerId == null => (
        words.cupStDraw,
        MatchTone.plain,
      ),
      MatchStatus.done => (words.cupStDone, MatchTone.plain),
      MatchStatus.bye => (words.cupBye, MatchTone.plain),
    };
    return MatchTile(
      first: _side(words, me, first: true),
      second: _side(words, me, first: false),
      status: status,
      tone: tone,
      isMine: isMine,
      onPressed: () => unawaited(showCupMatch(context, code, match)),
    );
  }

  MatchPlayer _side(AppLocalizations words, String me, {required bool first}) {
    final MatchSide(:userId, :score) = first ? match.first : match.second;
    final name = words.cupSide(cup, match, first: first);
    if (userId == null) return MatchPlayer(name: name);
    final hasWon = match.isDecided && match.winnerId == userId;
    return MatchPlayer(
      name: userId == me ? words.nameYou(name) : name,
      avatar: cup.avatarOf(userId, name, size: MatchTile.avatar),
      score: match.status == MatchStatus.done && !match.walkover
          ? '${score ?? ''}'
          : hasWon
          ? '✓'
          : '',
      isWinner: hasWon,
      isOut: match.winnerId != null && !hasWon,
    );
  }
}

/// What there is to know about a match, and to do with it.
Future<void> showCupMatch(
  BuildContext context,
  String code,
  TournamentMatch match,
) => showGameSheet(
  context,
  builder: (_) => _MatchSheet(code, round: match.round, slot: match.slot),
);

class _MatchSheet extends ConsumerWidget {
  const _MatchSheet(this.code, {required this.round, required this.slot});

  final String code;
  final int round;
  final int slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    // It changes under the open sheet, such as when the players start.
    final cup = ref.watch(shownCupProvider(code));
    final match = cup?.matches
        .where((m) => m.round == round && m.slot == slot)
        .firstOrNull;
    if (cup == null || match == null) return const SizedBox.shrink();
    final me = ref.watch(accountProvider)?.id ?? '';
    final id = match.id;
    final canAward = cup.tournament.hostId == me && match.isOpen && id != null;
    return GameSheet(
      title: words.stageTitle(cup.stage(round)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          SheetSubject(
            words.cupVersus(
              words.cupSide(cup, match, first: true),
              words.cupSide(cup, match, first: false),
            ),
          ),
          SmallNote(_note(words, cup, match)),
          if (match.isOpen && match.has(me)) PlayMatchButton(match),
          if (id != null && match.canWatch(me))
            GameButton(
              label: match.status == MatchStatus.playing
                  ? words.cupWatchLive
                  : words.cupWaitInRoom,
              kind: GameButtonKind.gold,
              icon: const GameIcon(GameIcons.eye),
              onPressed: () {
                final navigation = AppNavigation.of(context);
                Navigator.of(context).pop();
                navigation.open(AppScreen.watch.location(id));
              },
            ),
          if (canAward) _Award(code, cup, match),
        ],
      ),
    );
  }

  String _note(
    AppLocalizations words,
    TournamentDetail cup,
    TournamentMatch match,
  ) {
    final isKnockout = cup.tournament.format.isKnockout;
    final winner = cup.player(match.winnerId ?? '')?.name ?? '';
    final scores = [match.first.score ?? 0, match.second.score ?? 0];
    return switch (match.status) {
      MatchStatus.waiting => words.cupNoteWaiting,
      MatchStatus.ready when match.roomId != null => words.cupNoteInRoom,
      MatchStatus.ready => words.cupNoteReady,
      MatchStatus.playing when match.replays > 0 => words.cupNoteReplay(
        scores.first == scores.last ? '${scores.first}' : scores.join('–'),
      ),
      MatchStatus.playing => words.cupNotePlaying,
      MatchStatus.bye => words.cupNoteBye(winner),
      MatchStatus.done when match.winnerId == null => words.cupNoteDraw(
        '${scores.first}',
      ),
      MatchStatus.done when match.walkover =>
        isKnockout
            ? words.cupNoteWalkover(winner)
            : words.cupNoteAwarded(winner),
      MatchStatus.done =>
        isKnockout ? words.cupNoteThrough(winner) : words.cupNoteWon(winner),
    };
  }
}

/// For the organiser, when a player never comes.
class _Award extends ConsumerStatefulWidget {
  const _Award(this.code, this.cup, this.match);

  final String code;
  final TournamentDetail cup;
  final TournamentMatch match;

  @override
  ConsumerState<_Award> createState() => _AwardState();
}

class _AwardState extends ConsumerState<_Award> {
  bool _isBusy = false;

  Future<void> _give(String winnerId) async {
    if (_isBusy) return;
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final sheet = Navigator.of(context);
    setState(() => _isBusy = true);
    final result = await ref
        .read(cupProvider(widget.code).notifier)
        .ask((cups, _) => cups.award(widget.match.id!, winnerId: winnerId));
    if (result case Err(:final failure)) {
      if (mounted) setState(() => _isBusy = false);
      return toasts.showFailure(failure);
    }
    toasts.show(words.cupAwarded, ToastKind.ok);
    if (mounted) sheet.pop();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final isKnockout = widget.cup.tournament.format.isKnockout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x8,
      children: [
        const SizedBox(height: Space.x4),
        SectionTitle(words.cupAward),
        SmallNote(
          isKnockout ? words.cupAwardNoteThrough : words.cupAwardNoteWin,
        ),
        for (final side in [widget.match.first, widget.match.second])
          if (side case MatchSide(:final userId?, :final name?))
            ConfirmButton(
              label: isKnockout
                  ? words.cupGoesThrough(name)
                  : words.cupGetsWin(name),
              confirmLabel: words.cupTapConfirm,
              kind: GameButtonKind.secondary,
              busyLabel: _isBusy ? words.oneMoment : null,
              onConfirmed: () => unawaited(_give(userId)),
            ),
      ],
    );
  }
}
