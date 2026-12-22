import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/leaving.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/friends/pending_invites.dart';
import 'package:game_night/features/home/join_sheet.dart';
import 'package:game_night/features/home/ongoing_cards.dart';
import 'package:game_night/features/tournaments/tournament_copies.dart';
import 'package:game_night/features/tournaments/tournament_tile.dart';
import 'package:game_night/features/weekly/weekly_cards.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Every tournament this player is in, and those they can join.
class TournamentsScreen extends ConsumerWidget {
  const TournamentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    return GamePage(
      title: words.titleTournaments,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(myCupsProvider.notifier).refresh(),
        ref.read(openCupsProvider.notifier).refresh(),
        ref.read(weeklyCupsProvider.notifier).refresh(),
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          FeltButtonRow([
            FeltButton(
              label: words.cupsJoinShort,
              onPressed: () => unawaited(showJoinSheet(context)),
            ),
            FeltButton.gold(
              label: words.cupNew,
              onPressed: () => navigation.open(AppScreen.newTournament.path),
            ),
          ]),
          if (ref.watch(cupInvitesProvider).isNotEmpty)
            PendingInvites(cupInvitesProvider),
          CopyArea(myCupsProvider, icon: GameIcons.trophy, builder: _Cups.new),
        ],
      ),
    );
  }
}

enum _Tab { open, active, mine, history }

class _Cups extends ConsumerStatefulWidget {
  const _Cups(this.mine);

  final List<TournamentSummary> mine;

  @override
  ConsumerState<_Cups> createState() => _CupsState();
}

class _CupsState extends ConsumerState<_Cups> {
  /// Null until the player picks one.
  _Tab? _picked;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final me = ref.watch(accountProvider)?.id;
    final leaving = ref.watch(instantProvider);
    final mine = [
      for (final cup in widget.mine)
        if (!leaving.containsKey(leavingKey(cup.tournament.id))) cup,
    ];
    // Null while it isn't known, so nothing jumps to it later.
    final open = ref.watch(openCupsProvider).value;
    final toJoin = [...?open?.where((cup) => !cup.joined)];
    final weekly = ref.watch(weeklyCupsProvider).value ?? const <WeeklyCup>[];
    if (mine.isEmpty && toJoin.isEmpty && weekly.isEmpty) {
      return const _FirstCup();
    }

    bool isOver(TournamentSummary cup) =>
        cup.tournament.status == TournamentStatus.finished;
    final active = [...mine.where((cup) => !isOver(cup))];
    final own = [...mine.where((cup) => cup.tournament.hostId == me)];
    final done = [...mine.where(isOver)];
    final tab =
        _picked ??
        (active.isNotEmpty || weekly.isNotEmpty
            ? _Tab.active
            : toJoin.isNotEmpty
            ? _Tab.open
            : own.isNotEmpty
            ? _Tab.mine
            : _Tab.history);
    final next = ref
        .watch(ongoingProvider)
        .value
        ?.whereType<OngoingMatch>()
        .firstOrNull;
    void create() => navigation.open(AppScreen.newTournament.path);
    bool isAt(TournamentSummary cup, TournamentStatus status) =>
        cup.tournament.status == status;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x12,
      children: [
        if (next != null)
          MatchBanner(
            kicker: words.cupMatchReady,
            title: next.stage.tournament,
            stage: words.stageTitle(next.stage),
            action: words.play,
            onPressed: () => navigation.open(
              AppScreen.tournament.location(next.tournamentCode),
            ),
          ),
        ScrollPills<_Tab>(
          options: {
            _Tab.open: words.cupTabOpen,
            _Tab.active: words.cupTabActive,
            _Tab.mine: words.cupTabMine,
            _Tab.history: words.cupTabHistory,
          },
          counts: {
            _Tab.open: toJoin.length,
            _Tab.active: active.length,
            _Tab.mine: own.length,
            _Tab.history: done.length,
          },
          value: tab,
          onChanged: (tab) => setState(() => _picked = tab),
        ),
        ...switch (tab) {
          _Tab.open =>
            toJoin.isEmpty
                ? [_Empty(words.cupsNoneOpen, words.cupNew, create)]
                : _tiles(toJoin),
          _Tab.active =>
            active.isEmpty && weekly.isEmpty
                ? [_Empty(words.cupsNoneActive, words.cupStartOne, create)]
                : [
                    ..._group(
                      words.cupsLive,
                      active.where((c) => isAt(c, TournamentStatus.playing)),
                    ),
                    ..._group(
                      words.cupsSignUp,
                      active.where(
                        (c) => isAt(c, TournamentStatus.registration),
                      ),
                    ),
                    if (weekly.isNotEmpty) WeeklyCards(weekly),
                  ],
          _Tab.mine =>
            own.isEmpty
                ? [_Empty(words.cupsNoneMine, words.cupCreateOne, create)]
                : [
                    ..._group(words.cupsRunning, own.where((c) => !isOver(c))),
                    ..._group(words.cupsFinished, own.where(isOver)),
                  ],
          _Tab.history =>
            done.isEmpty
                ? [_Empty(words.cupsNoneHistory)]
                : [
                    ..._group(
                      words.cupsWon,
                      done.where((c) => c.tournament.championId == me),
                    ),
                    ..._group(
                      words.cupsFinished,
                      done.where((c) => c.tournament.championId != me),
                    ),
                  ],
        },
        if (tab != _Tab.open && active.isNotEmpty) FeltNote(words.swipeCups),
      ],
    );
  }

  List<Widget> _tiles(Iterable<TournamentSummary> cups) => [
    for (final cup in cups)
      TournamentTile(cup, key: ValueKey(cup.tournament.id)),
  ];

  List<Widget> _group(String title, Iterable<TournamentSummary> cups) =>
      cups.isEmpty
      ? const []
      : [FeltHeading(title, count: cups.length), ..._tiles(cups)];
}

class _Empty extends StatelessWidget {
  const _Empty(this.message, [this.action, this.onAction]);

  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => GameCard(
    child: StatePanel(
      icon: const GameIcon(GameIcons.trophy),
      message: message,
      actionLabel: action,
      onAction: onAction,
    ),
  );
}

/// What a tournament is, for someone who hasn't been in one.
class _FirstCup extends StatelessWidget {
  const _FirstCup();

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: CupArt(110)),
          const SizedBox(height: Space.x8),
          CardTitle(words.cupIntroTitle, textAlign: TextAlign.center),
          Lead(words.cupIntroBody, textAlign: TextAlign.center),
          GuideSteps([
            (words.cupStepCreate, words.cupStepCreateNote),
            (words.cupStepInvite, words.cupStepInviteNote),
            (words.cupStepPlay, words.cupStepPlayNote),
          ]),
          const SizedBox(height: Space.x18),
          GameButton(
            label: words.cupCreateOne,
            kind: GameButtonKind.gold,
            onPressed: () =>
                AppNavigation.of(context).open(AppScreen.newTournament.path),
          ),
        ],
      ),
    );
  }
}
