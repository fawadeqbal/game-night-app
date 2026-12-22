import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/collect_button.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/reward_view.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/activity_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

final CopyProvider<Activities> activitiesProvider = copyProvider(
  (services) => services.rewards.activities(),
);

/// Something to do for a reward, with the way to collect it once it is done.
class ActivityLine extends ConsumerWidget {
  const ActivityLine(
    this.activity, {
    this.milestone,
    this.isLocked = false,
    super.key,
  });

  final Activity activity;

  /// Shows the tiers.
  final Milestone? milestone;

  /// A tier before it has to be collected first.
  final bool isLocked;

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
      action: activity.isReady && !isLocked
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
