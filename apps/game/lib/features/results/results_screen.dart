import 'dart:async';
import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/alerts/alerts_sheet.dart';
import 'package:game_night/features/history/earlier_games.dart';
import 'package:game_night/features/results/after_actions.dart';
import 'package:game_night/features/results/everyone_played.dart';
import 'package:game_night/features/results/game_hero.dart';
import 'package:game_night/features/results/rematch_dock.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/features/results/rewards_session.dart';
import 'package:game_night/features/results/rewards_view.dart';
import 'package:game_night/features/results/room_closes.dart';
import 'package:game_night/features/room/leave_room.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/features/talk/talk_strip.dart';
import 'package:game_night/features/talk/watchers.dart';
import 'package:game_night/features/tournaments/champion_moment.dart';
import 'package:game_night/features/tournaments/champion_news.dart';
import 'package:game_night/features/tournaments/match_cup.dart';
import 'package:game_night/features/tournaments/match_dock.dart';
import 'package:game_night/features/tournaments/match_words.dart';
import 'package:game_night/features/voice/voice_strip.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The end of a game in a room: who won, what it paid, and playing again. The
/// same for every game.
class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen(this.code, {super.key});

  final String code;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  /// The results are read before anything covers them.
  static const _reading = Duration(milliseconds: 1600);

  Timer? _read;

  /// Notifications are offered once the results have had their time.
  static const _enjoying = Duration(milliseconds: 4500);

  Timer? _offer;

  /// What there is to celebrate, one after the other: the pot first.
  final _moments = Queue<WidgetBuilder>();
  bool _isShowing = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(rewardsProvider(widget.code), (_, rewards) {
      _payOut();
      final paid = rewards?.value;
      final session = ref.read(rewardsProvider(widget.code).notifier);
      if (paid == null || !session.takeLevelUp()) return;
      _moments.addLast(_levelUp(paid));
      _celebrate();
    }, fireImmediately: true);
    // The pot's own news may come a moment after the game's end.
    ref.listenManual(resultProvider(widget.code), (_, _) => _payOut());
    final result = ref.read(resultProvider(widget.code));
    if (result?.room.matchId case final matchId?) {
      ref.listenManual(
        cupOfMatchProvider(matchId),
        (_, of) => unawaited(_onFinal(of)),
        fireImmediately: true,
      );
    }
    if (result == null || !result.isNew) return;
    ref.read(cueProvider)(result.outcome.iWon ? Cue.win : Cue.over);
    if (result.outcome.mine != null) _offerAlerts();
  }

  void _offerAlerts() => _offer = Timer(_enjoying, () {
    // After the celebrations, not between them.
    if (_isShowing || (_read?.isActive ?? false)) return _offerAlerts();
    final isHere = ModalRoute.of(context)?.isCurrent ?? false;
    if (isHere) offerAlerts(Navigator.of(context));
  });

  bool _askedPrize = false;

  /// The final just ended: the champion's moment, or the runner-up's.
  Future<void> _onFinal(CupOfMatch? of) async {
    final result = ref.read(resultProvider(widget.code));
    final end = of?.endFor(ref.read(accountProvider)?.id);
    final isLast = end == MatchEnd.champion || end == MatchEnd.runnerUp;
    if (_askedPrize || !isLast || !(result?.isNew ?? false)) return;
    if (result!.outcome.mine == null) return;
    _askedPrize = true;
    final news = ref.read(championNewsProvider);
    final prize = await news.find(of!.tournament.code);
    if (prize == null || !mounted) return;
    _moments.addLast((_) => ChampionMoment(prize));
    _celebrate();
  }

  /// The pot, once the player's new balance is known too.
  void _payOut() {
    final code = widget.code;
    if (ref.read(rewardsProvider(code))?.isLoading ?? false) return;
    if (!ref.read(resultProvider(code).notifier).takeWinnings()) return;
    _moments.addFirst(_potWon(ref.read(resultProvider(code))!));
    _celebrate();
  }

  void _celebrate() {
    if (!_isShowing) _read ??= Timer(_reading, () => unawaited(_showAll()));
  }

  Future<void> _showAll() async {
    _read = null;
    _isShowing = true;
    while (_moments.isNotEmpty &&
        mounted &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      ref.read(cueProvider)(Cue.win);
      await showCelebration<void>(context, builder: _moments.removeFirst());
    }
    _isShowing = false;
  }

  WidgetBuilder _potWon(GameResult result) {
    final won = result.winnings;
    final coins = ref.read(progressProvider).value?.value.balance.coins;
    final tier = ref.read(configProvider).tierOf(result.room.stake);
    final me = ref.read(accountProvider)?.name;
    final others = [...result.pot!.names]..remove(me);
    return (context) {
      final words = AppLocalizations.of(context);
      return CelebrationMoment(
        headline: others.isEmpty
            ? words.potWonHeadline
            : words.potSplitHeadline,
        art: MomentGlow(child: CoinPile(tier: tier, width: 150)),
        winnings: won,
        title: others.isEmpty
            ? words.potAllYours
            : words.potSharedWith(words.listed(others)),
        balance: coins == null || coins < won ? null : coins - won,
        action: words.collectCoins,
        onAction: () => Navigator.of(context).pop(),
      );
    };
  }

  WidgetBuilder _levelUp(GameRewards paid) => (context) {
    final words = AppLocalizations.of(context);
    return CelebrationMoment(
      headline: words.levelUp,
      art: LevelArt('${paid.level}'),
      title: words.levelUpTitle('${paid.level}'),
      subline: words.levelUpNote,
      action: words.great,
      onAction: () => Navigator.of(context).pop(),
    );
  };

  @override
  void dispose() {
    _read?.cancel();
    _offer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.code;
    final result = ref.watch(resultProvider(code));
    final userId = ref.watch(accountProvider.select((account) => account?.id));
    if (result == null || userId == null) return const SizedBox.shrink();
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final outcome = result.outcome;
    final isPlayer = outcome.mine != null;
    final others = result.snapshot.players.length - result.gone.length - 1;
    final matchId = result.room.matchId;
    final match = matchId == null
        ? null
        : ref.watch(cupOfMatchProvider(matchId));
    final said = matchId == null
        ? null
        : words.matchSaid(result, match, me: userId);
    final isCheer =
        outcome.iWon || (match?.endFor(null) == MatchEnd.champion && !isPlayer);
    final page = ResultScaffold(
      title: result.room.matchId == null
          ? words.titleRoom
          : words.titleTournament,
      onBack: navigation.back,
      strip: RoomStrip.page(
        start: [
          if (isPlayer || matchId != null) ChatButton(code),
          WatchersButton(code),
          VoiceStrip(code),
        ],
        middle: TalkPops(code),
        end: [EmoteButton(code)],
      ),
      hero: GameHero(result, said: said),
      onRefresh: () => refreshRoom(ref, code),
      rewards: ref.watch(rewardsProvider(code)) == null
          ? null
          : RewardsView(code),
      dock: matchId != null
          ? MatchDock(result, match)
          : isPlayer
          ? RematchDock(result, userId: userId)
          : ActionDock(
              child: DockButton(
                label: words.goHome,
                onPressed: navigation.home,
              ),
            ),
      children: [
        if (isPlayer && others > 0) CheerRow(code),
        if (match?.endFor(userId, isTied: outcome.isTie) == MatchEnd.replay)
          Center(child: BackToCup(match!)),
        AfterActions(result),
        if (outcome.players.length > 1)
          EveryonePlayed(
            result,
            userId: userId,
            isBot: (ref.watch(botsProvider).value ?? const RoomBots()).isBot,
          ),
        if (isPlayer && matchId == null) ...[
          RoomCloses(
            result.room,
            onOver: () =>
                unawaited(ref.read(roomProvider(code).notifier).refresh()),
          ),
          LeaveRoom(result.room, others: others),
          EarlierGames(code, result.room.id, upTo: result.room.round - 1),
        ],
      ],
    );
    return Confetti(isOn: result.isNew && isCheer, child: page);
  }
}
