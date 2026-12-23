import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/alerts/alerts_sheet.dart';
import 'package:game_night/features/tournaments/cup_session.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

/// A tournament someone was invited to: what it is, what it costs, and one
/// button to be in.
class CupInvitation extends ConsumerStatefulWidget {
  const CupInvitation(this.cup, {super.key});

  final TournamentPreview cup;

  @override
  ConsumerState<CupInvitation> createState() => _CupInvitationState();
}

class _CupInvitationState extends ConsumerState<CupInvitation> with Submitting {
  TournamentPreview get _cup => widget.cup;

  Future<void> _join() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final navigator = Navigator.of(context);
    final isIn = await submit(ref.read(cupProvider(_cup.code).notifier).join);
    if (!isIn) return;
    toasts.show(
      _cup.fee > 0 ? words.cupPaid(_number(_cup.fee)) : words.cupYoureIn,
      ToastKind.ok,
    );
    offerAlerts(navigator, isForMatch: true);
  }

  static String _number(int coins) =>
      NumberFormat.decimalPattern().format(coins);

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final c = GameColors.of(context);
    final config = ref.watch(configProvider);
    final TournamentPreview(:game, :format, :fee, :players, :maxPlayers) = _cup;
    final isOpen = _cup.status == TournamentStatus.registration;
    final closed = switch (_cup.status) {
      TournamentStatus.finished => words.cupOver(
        _cup.championName ?? words.cupNoChampion,
      ),
      TournamentStatus.playing => words.cupStarted,
      TournamentStatus.registration when players >= maxPlayers => words.cupFull,
      TournamentStatus.registration when !_cup.canJoin => words.cupClubsOnly,
      TournamentStatus.registration => null,
    };
    return GamePage(
      title: words.titleTournament,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      onRefresh: ref.read(cupProvider(_cup.code).notifier).refresh,
      child: GameCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x8,
          children: [
            const Center(child: CupArt(96)),
            Text(
              words.cupInvitedYou(_cup.hostName ?? words.aFriend),
              textAlign: TextAlign.center,
              style: GameType.body(
                FontSizes.base,
                weight: GameFonts.extraBold,
              ).copyWith(color: c.muted),
            ),
            CardTitle(_cup.name, textAlign: TextAlign.center),
            Lead(
              [
                words.gameName(game),
                words.cupFormatName(format),
                words.rulesLine(_cup.rules),
              ].join(' · '),
              textAlign: TextAlign.center,
            ),
            if ((_cup.clubAName, _cup.clubBName) case (final a?, final b?))
              SmallNote(words.cupVersus(a, b), textAlign: TextAlign.center),
            Row(
              spacing: Space.x10,
              children: [
                Expanded(child: _Count('$players', words.cupJoinedCount)),
                if (isOpen)
                  Expanded(
                    child: _Count(
                      '${(maxPlayers - players).clamp(0, maxPlayers)}',
                      words.cupSpotsLeft,
                    ),
                  ),
              ],
            ),
            if (fee > 0)
              IconNote(
                icon: const CoinIcon(size: 20),
                text: [
                  words.cupFeeSoFar(_number(fee), _number(_cup.pot)),
                  words.cupPrize(format, config.winnerPercentOf(game)),
                ].join(' '),
              ),
            if (problem case final problem?) Notice(problem),
            if (closed != null) ...[
              NoteStrip(icon: GameIcons.lock, text: closed),
              GameButton(
                label: words.cupMyTournaments,
                kind: GameButtonKind.gold,
                onPressed: () =>
                    AppNavigation.of(context)
                        .replace(AppScreen.tournaments.path),
              ),
            ] else
              GameButton(
                label: fee > 0
                    ? words.cupJoinFor(_number(fee))
                    : words.cupJoinFree,
                kind: GameButtonKind.gold,
                icon: fee > 0 ? const CoinIcon(size: 22) : null,
                busyLabel: isBusy ? words.cupJoining : null,
                onPressed: () => unawaited(_join()),
              ),
          ],
        ),
      ),
    );
  }
}

/// `.kpis div`: a number and what it counts.
class _Count extends StatelessWidget {
  const _Count(this.number, this.of);

  final String number;
  final String of;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Space.x10),
        decoration: BoxDecoration(
          color: c.soft,
          borderRadius: BorderRadius.circular(Radii.button),
        ),
        child: Column(
          children: [
            Text(
              number,
              style: GameType.display(FontSizes.h1).copyWith(color: c.ink),
            ),
            SmallNote(of, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
