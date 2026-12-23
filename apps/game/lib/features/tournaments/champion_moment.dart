import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/tournaments/champion_news.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The whole screen for the champion, and for the runner-up when second place
/// paid: the cup, the final and every prize, to collect with one tap.
class ChampionMoment extends ConsumerStatefulWidget {
  const ChampionMoment(this.prize, {super.key});

  final CupPrize prize;

  @override
  ConsumerState<ChampionMoment> createState() => _ChampionMomentState();
}

class _ChampionMomentState extends ConsumerState<ChampionMoment> {
  static const double _icon = 26;
  static const _crown = Size(31, 22);

  CupPrize get prize => widget.prize;

  @override
  void initState() {
    super.initState();
    final news = ref.read(championNewsProvider);
    unawaited(Future.microtask(() => news.seen(prize)));
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final me = ref.watch(accountProvider);
    final CupPrize(:cup, :coins, :gems, :isChampion, :items) = prize;
    final Tournament(:name, :code) = cup.tournament;
    final balance = ref.read(progressProvider).value?.value.balance.coins;
    final player = me?.name ?? words.you;
    return CelebrationMoment(
      headline: isChampion ? words.championHeadline : words.runnerUpHeadline,
      art: TrophyArt(
        isSilver: !isChampion,
        winners: [
          PlayerFace(
            name: player,
            color: PlayerAvatar.colorOf(me?.id ?? ''),
            image: ref.watch(playerPhotoProvider(me?.id ?? '')),
            frame: ref.watch(myFrameProvider),
          ),
        ],
      ),
      title: name,
      subline: _lineOf(words, me?.id ?? ''),
      winnings: coins == 0 ? null : coins,
      balance: coins == 0 ? null : balance,
      rewards: [
        if (gems > 0)
          RewardTile.count(
            kind: RewardKind.gems,
            icon: const GemIcon(size: _icon),
            amount: gems,
            label: words.rewardGems,
          ),
        if (isChampion)
          RewardTile(
            kind: RewardKind.title,
            icon: const CustomPaint(size: _crown, painter: CrownPainter()),
            value: words.cupChampion,
            label: words.rewardTitle,
          ),
      ],
      hasConfetti: isChampion,
      action: items.isEmpty ? words.great : words.collectCoins,
      busyLabel: words.collecting,
      onCollect: items.isEmpty ? null : _collect,
      onAction: () => Navigator.of(context).pop(),
      shareLabel: isChampion ? words.shareYourWin : null,
      onShare: () => unawaited(
        ref
            .read(servicesProvider)
            .sharing
            .share(
              words.championShare(
                code == null ? InviteLink.site : InviteLink.tournament(code),
                name,
              ),
              title: name,
              from: placeOf(context),
            ),
      ),
    );
  }

  /// How the last match went.
  String _lineOf(AppLocalizations words, String me) {
    final last = prize.last;
    if (last == null) return words.championTable;
    final champion = prize.cup.tournament.championName ?? words.someone;
    final other =
        (last.first.userId == me ? last.second : last.first).name ??
        words.someone;
    final scores = [last.first.score ?? 0, last.second.score ?? 0]..sort();
    if (last.walkover || scores.last == 0) {
      return prize.isChampion
          ? words.championBeat(other)
          : words.runnerUpLost(champion);
    }
    final score = words.cupScoreTo('${scores.last}', '${scores.first}');
    return prize.isChampion
        ? words.championBeatScore(other, score)
        : words.runnerUpLostScore(champion, score);
  }

  Future<bool> _collect() async {
    final services = ref.read(servicesProvider);
    final toasts = ref.read(toastsProvider.notifier);
    for (final item in prize.items) {
      final result = await services.rewards.collect(item.id);
      if (result case Err(:final failure)) {
        // Taken already on another phone, or before a try that broke off.
        final left = (await services.rewards.stash().load()).valueOrNull;
        final isTaken =
            left != null && left.waiting.every((other) => other.id != item.id);
        if (isTaken) continue;
        toasts.showFailure(failure);
        return false;
      }
    }
    return true;
  }
}
