import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/collect_button.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/reward_view.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/locker/balance.dart';
import 'package:game_night/l10n/activity_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/l10n/wallet_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

final CopyProvider<Stash> stashProvider = copyProvider(
  (services) => services.rewards.stash(),
);

/// Rewards that wait to be collected.
class StashScreen extends ConsumerWidget {
  const StashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return GamePage(
      title: words.titleStash,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      actions: const [BalanceButton()],
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(stashProvider.notifier).refresh(),
      ]),
      child: CopyArea<Stash>(
        stashProvider,
        icon: GameIcons.ecoicChest,
        builder: (stash) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x12,
          children: [
            _Summary(stash),
            for (final item in stash.waiting)
              _Waiting(item, key: ValueKey(item.id)),
            for (final activity in stash.activities)
              _Done(activity, key: ValueKey(activity.id)),
            if (stash.recent.isNotEmpty) ...[
              FeltHeading(words.stashRecent),
              for (final item in stash.recent)
                _Waiting(item, key: ValueKey(item.id)),
            ],
          ],
        ),
      ),
    );
  }
}

/// How much waits, and all of it in one tap.
class _Summary extends ConsumerWidget {
  const _Summary(this.stash);

  final Stash stash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final count = stash.count;
    if (count == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          OfferRow(
            emoji: '📦',
            title: words.stashNone,
            detail: words.stashNoneNote,
            action: null,
          ),
          FeltButtonRow([
            FeltButton(
              label: words.stashActivities,
              icon: const GameIcon(GameIcons.ecoicGoals),
              onPressed: () => navigation.open(AppScreen.activities.path),
            ),
            FeltButton(
              label: words.stashShop,
              icon: const GameIcon(GameIcons.ecoicCart),
              onPressed: () => navigation.open(AppScreen.store.path),
            ),
          ]),
        ],
      );
    }
    final total = [
      for (final item in stash.waiting) item.reward,
      for (final activity in stash.activities) activity.reward,
    ].total;
    return OfferRow(
      emoji: '🧰',
      title: words.stashWaiting(count),
      isReady: true,
      action: count == 1
          ? null
          : CollectButton(
              label: words.stashClaimAll,
              title: words.stashClaimed(count),
              onCollect: ref.read(servicesProvider).rewards.collectAll,
            ),
      child: RewardView(total),
    );
  }
}

class _Waiting extends ConsumerWidget {
  const _Waiting(this.item, {super.key});

  final StashItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final (emoji, why) = words.walletReason(item.source);
    final services = ref.watch(servicesProvider);
    final now = services.clock.now();
    return OfferRow(
      emoji: emoji,
      title: why,
      detail: words.whenItWas(item.claimedAt ?? item.at, now),
      action: item.claimedAt == null
          ? CollectButton(
              title: why,
              onCollect: () => services.rewards.collect(item.id),
            )
          : null,
      child: RewardView(item.reward),
    );
  }
}

class _Done extends ConsumerWidget {
  const _Done(this.activity, {super.key});

  final Activity activity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final title = words.activityTitle(activity.title);
    return OfferRow(
      emoji: activity.icon,
      title: title,
      detail: words.activityKind(activity),
      action: CollectButton(
        title: title,
        onCollect: () =>
            ref.read(servicesProvider).rewards.collectActivity(activity.id),
      ),
      child: RewardView(activity.reward),
    );
  }
}
