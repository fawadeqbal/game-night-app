import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/collect_button.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/reward_view.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/time_left.dart';
import 'package:game_night/features/activities/daily_part.dart';
import 'package:game_night/features/locker/balance.dart';
import 'package:game_night/l10n/activity_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

final CopyProvider<Activities> activitiesProvider = copyProvider(
  (services) => services.rewards.activities(),
);

/// What there is to do for a reward: today, this week and for good.
class ActivitiesScreen extends ConsumerStatefulWidget {
  const ActivitiesScreen(this.address, {super.key});

  /// `daily`, `weekly` or `milestones`.
  final String? address;

  @override
  ConsumerState<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends ConsumerState<ActivitiesScreen> {
  late ActivityKind _kind = _kindOf(widget.address);

  static ActivityKind _kindOf(String? address) => switch (address) {
    'weekly' => ActivityKind.weekly,
    'milestones' => ActivityKind.milestone,
    _ => ActivityKind.daily,
  };

  @override
  void didUpdateWidget(ActivitiesScreen old) {
    super.didUpdateWidget(old);
    if (old.address != widget.address) _kind = _kindOf(widget.address);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final activities = ref.watch(activitiesProvider).value;
    return GamePage(
      title: words.titleActivities,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      actions: const [BalanceButton()],
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(activitiesProvider.notifier).refresh(),
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          GameTabs<ActivityKind>(
            columns: 3,
            tabs: {
              ActivityKind.daily: words.actTabDaily,
              ActivityKind.weekly: words.actTabWeekly,
              ActivityKind.milestone: words.actTabMilestones,
            },
            counts: {
              for (final kind in ActivityKind.values)
                kind: activities?.readyIn(kind) ?? 0,
            },
            value: _kind,
            onChanged: (kind) => setState(() => _kind = kind),
          ),
          if (_kind == ActivityKind.daily) const DailyPart(),
          CopyArea<Activities>(
            activitiesProvider,
            icon: GameIcons.ecoicGoals,
            builder: (activities) => _Rows(_kind, activities),
          ),
        ],
      ),
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows(this.kind, this.activities);

  final ActivityKind kind;
  final Activities activities;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    Widget resets(DateTime at) => TimeLeft(
      at,
      builder: (context, left) => FeltTag(words.actResets(words.waitFor(left))),
    );
    final tag = switch (kind) {
      ActivityKind.daily => resets(activities.dayEnds),
      ActivityKind.weekly => resets(activities.weekEnds),
      ActivityKind.milestone => FeltTag(words.actForGood),
    };
    final isLarge = isLargeText(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        FeltHeading(switch (kind) {
          ActivityKind.daily => words.actMissions,
          ActivityKind.weekly => words.actThisWeek,
          ActivityKind.milestone => words.actTabMilestones,
        }, trailing: isLarge ? null : tag),
        if (isLarge)
          Align(alignment: AlignmentDirectional.topStart, child: tag),
        if (kind == ActivityKind.milestone)
          for (final milestone in activities.milestones)
            _Row(
              milestone.current,
              milestone: milestone,
              key: ValueKey(milestone.current.metric),
            )
        else
          for (final activity in activities.of(kind))
            _Row(activity, key: ValueKey(activity.id)),
      ],
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row(this.activity, {this.milestone, super.key});

  final Activity activity;
  final Milestone? milestone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final title = words.activityTitle(activity.title);
    return ActivityRow(
      emoji: activity.icon,
      title: title,
      share: activity.share,
      status: activity.claimed
          ? words.actClaimed
          : '${formatShort(activity.progress)}/${formatShort(activity.goal)}',
      reward: RewardView(activity.reward),
      tiers: switch (milestone) {
        null => null,
        Milestone(:final tiers, :final done) => TierDots(
          count: tiers.length,
          done: done,
          label: done == tiers.length
              ? words.actTiersDone
              : words.actTier('${tiers.length}', '${done + 1}'),
        ),
      },
      action: activity.isReady
          ? CollectButton(
              // Another tier takes this one's place.
              key: ValueKey(activity.id),
              title: title,
              onCollect: () => ref
                  .read(servicesProvider)
                  .rewards
                  .collectActivity(activity.id),
            )
          : null,
    );
  }
}
