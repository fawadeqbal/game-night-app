import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/results/after_actions.dart';
import 'package:game_night/features/results/everyone_played.dart';
import 'package:game_night/features/results/game_hero.dart';
import 'package:game_night/features/results/rematch_dock.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/features/results/rewards_session.dart';
import 'package:game_night/features/results/rewards_view.dart';
import 'package:game_night/features/results/room_closes.dart';
import 'package:game_night/features/room/leave_room.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/features/talk/talk_strip.dart';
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

  Timer? _levelUp;

  @override
  void initState() {
    super.initState();
    ref.listenManual(rewardsProvider(widget.code), (_, rewards) {
      final paid = rewards?.value;
      final session = ref.read(rewardsProvider(widget.code).notifier);
      if (paid == null || !session.takeLevelUp()) return;
      _levelUp = Timer(_reading, () => unawaited(_celebrate(paid)));
    }, fireImmediately: true);
    final result = ref.read(resultProvider(widget.code));
    if (result == null || !result.isNew) return;
    ref.read(buzzProvider)(
      result.outcome.iWon ? BuzzKind.heavy : BuzzKind.medium,
    );
  }

  Future<void> _celebrate(GameRewards paid) async {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    ref.read(buzzProvider)(BuzzKind.heavy);
    await showCelebration(
      context,
      builder: (context) {
        final words = AppLocalizations.of(context);
        return CelebrationMoment(
          headline: words.levelUp,
          art: LevelArt('${paid.level}'),
          title: words.levelUpTitle('${paid.level}'),
          subline: words.levelUpNote,
          action: words.great,
          onAction: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  @override
  void dispose() {
    _levelUp?.cancel();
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
    final page = ResultScaffold(
      title: words.titleRoom,
      onBack: navigation.back,
      strip: RoomStrip.page(
        start: [ChatButton(code)],
        middle: TalkPops(code),
        end: [EmoteButton(code)],
      ),
      hero: GameHero(result),
      onRefresh: () => refreshRoom(ref, code),
      rewards: ref.watch(rewardsProvider(code)) == null
          ? null
          : RewardsView(code),
      dock: isPlayer
          ? RematchDock(result, userId: userId)
          : ActionDock(
              child: DockButton(
                label: words.goHome,
                onPressed: navigation.home,
              ),
            ),
      children: [
        if (isPlayer && others > 0) CheerRow(code),
        AfterActions(result),
        if (outcome.players.length > 1)
          EveryonePlayed(
            result,
            userId: userId,
            isBot: (ref.watch(botsProvider).value ?? const RoomBots()).isBot,
          ),
        if (isPlayer) ...[
          RoomCloses(
            result.room,
            onOver: () =>
                unawaited(ref.read(roomProvider(code).notifier).refresh()),
          ),
          LeaveRoom(result.room, others: others),
        ],
      ],
    );
    return result.isNew && outcome.iWon ? Confetti(child: page) : page;
  }
}
