import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:game_night/features/shell/closed_screens.dart';
import 'package:game_night/features/tournaments/champion_news.dart';
import 'package:game_night/features/tournaments/cup_invitation.dart';
import 'package:game_night/features/tournaments/cup_news.dart';
import 'package:game_night/features/tournaments/cup_parts.dart';
import 'package:game_night/features/tournaments/cup_play.dart';
import 'package:game_night/features/tournaments/cup_session.dart';
import 'package:game_night/features/tournaments/cup_sign_up.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A tournament from its sign-up to its champion. The tournament itself says
/// which of them is on, so everyone moves on together.
class TournamentScreen extends ConsumerWidget {
  const TournamentScreen(this.code, {super.key});

  final String code;

  /// What happened between two looks at it.
  void _tell(BuildContext context, WidgetRef ref, CupView? was, CupView now) {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    if (now.end != was?.end) {
      switch (now.end) {
        case CupEnd.removed:
          toasts.show(words.cupRemovedYou);
          AppNavigation.of(context).replace(AppScreen.tournaments.path);
        case CupEnd.left:
          AppNavigation.of(context).replace(AppScreen.tournaments.path);
        default:
      }
      return;
    }
    if ((was?.detail, now.detail) case (final before?, final after?)) {
      final me = ref.read(accountProvider)?.id ?? '';
      final news = cupNews(words, before, after, me: me);
      if (news != null) toasts.show(news);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = cupProvider(code);
    ref.listen(provider, (was, now) => _tell(context, ref, was, now));
    final words = AppLocalizations.of(context);
    final cup = ref.watch(shownCupProvider(code));
    return switch (ref.watch(provider)) {
      CupView(end: CupEnd.removed || CupEnd.left) => _opening(context, words),
      CupView(:final end?) => ClosedScreen(
        bar: words.titleTournament,
        title: end == CupEnd.deleted ? words.cupGoneTitle : words.cupNotFound,
        body: end == CupEnd.deleted
            ? words.cupWasDeleted
            : CupSession.isId(code)
            ? words.cupNotShown
            : words.cupNotFoundBody(code),
        buttons: [
          GameButton(
            label: words.cupMyTournaments,
            kind: GameButtonKind.gold,
            onPressed: () =>
                AppNavigation.of(context).replace(AppScreen.tournaments.path),
          ),
        ],
      ),
      _ when cup != null => ChampionGate(
        code: code,
        isOver: cup.tournament.status == TournamentStatus.finished,
        child: _CupPage(code, cup),
      ),
      CupView(:final preview?) => CupInvitation(preview),
      CupView(:final failure?) => ClosedScreen(
        bar: words.titleTournament,
        title: words.cupNotOpened,
        body: words.problem(failure),
        buttons: [
          GameButton(
            label: words.tryAgain,
            kind: GameButtonKind.gold,
            onPressed: () => ref.read(provider.notifier).refresh(),
          ),
        ],
      ),
      _ => _opening(context, words),
    };
  }

  Widget _opening(BuildContext context, AppLocalizations words) => GamePage(
    title: words.titleTournament,
    onBack: AppNavigation.of(context).back,
    centered: true,
    child: LoadingDice(words.cupOpening),
  );
}

class _CupPage extends ConsumerWidget {
  const _CupPage(this.code, this.cup);

  final String code;
  final TournamentDetail cup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final Tournament(:name, :game, :rules, :format, :status, :hostId) =
        cup.tournament;
    final isSignUp = status == TournamentStatus.registration;
    final (stages, now) = _stages(words);
    return GamePage(
      title: words.titleTournament,
      onBack: AppNavigation.of(context).back,
      actions: [HowToButton(rules)],
      dock: isSignUp ? ActionDock(child: CupStart(code, cup)) : null,
      onRefresh: ref.read(cupProvider(code).notifier).refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x16,
        children: [
          TournamentHero(
            about: [
              words.gameName(game),
              if (!format.isKnockout) words.cupFormatName(format),
              words.rulesLine(rules),
            ].join(' · '),
            name: name,
            tags: [cupStatusTag(words, status)],
            note: [
              words.playersCount(cup.players.length),
              if (hostId == ref.watch(accountProvider)?.id)
                words.cupYouOrganise,
            ].join(' · '),
          ),
          StageTrack(stages, now: now),
          if (isSignUp) CupSignUp(code, cup) else CupPlay(code, cup),
        ],
      ),
    );
  }

  /// From the sign-up to the champion, and where it is now.
  (List<String>, int) _stages(AppLocalizations words) {
    final Tournament(:format, :status) = cup.tournament;
    final live = cup.liveRound;
    final middle = [
      if (format.isKnockout)
        for (var round = 1; round <= cup.rounds; round++)
          words.stageTitle(cup.stage(round))
      else if (status == TournamentStatus.registration)
        words.cupFixtures
      else
        words.cupMatchdayOf('${live ?? cup.rounds}', '${cup.rounds}'),
    ];
    return (
      [
        words.cupSignUp,
        ...middle,
        if (format == TournamentFormat.clubs)
          words.cupResult
        else
          words.cupChampion,
      ],
      switch (status) {
        TournamentStatus.registration => 0,
        TournamentStatus.playing => format.isKnockout ? live ?? 1 : 1,
        TournamentStatus.finished => middle.length + 1,
      },
    );
  }
}
