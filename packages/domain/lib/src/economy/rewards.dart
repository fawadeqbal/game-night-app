import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/economy/reward.dart';
import 'package:gn_domain/src/kept.dart';

part 'rewards.freezed.dart';

/// Rewards waiting to be collected.
@freezed
abstract class Stash with _$Stash {
  const factory Stash({
    required List<StashItem> waiting,

    /// Finished activities whose reward hasn't been taken.
    required List<Activity> activities,

    /// Collected lately, newest first.
    required List<StashItem> recent,
  }) = _Stash;

  const Stash._();

  int get count => waiting.length + activities.length;
}

@freezed
abstract class StashItem with _$StashItem {
  const factory StashItem({
    required int id,
    required DateTime at,

    /// Where it came from, such as `champion:CODE` or `season:2026-11`.
    required String source,
    required Reward reward,
    DateTime? claimedAt,
  }) = _StashItem;
}

enum ActivityKind { daily, weekly, milestone }

/// Something to do for a reward.
@freezed
abstract class Activity with _$Activity {
  const factory Activity({
    required String id,
    required ActivityKind kind,
    required String title,
    required String icon,
    required Reward reward,
    @Default(1) int tier,
    @Default(1) int goal,
    @Default(1) int progress,
    @Default(false) bool claimed,

    /// What it counts, such as `games`. The tiers of a milestone share it.
    @Default('') String metric,
  }) = _Activity;

  const Activity._();

  bool get isReady => !claimed && progress >= goal;

  /// How much of it is done, from 0 to 1.
  double get share => goal == 0 ? 1 : (progress / goal).clamp(0, 1).toDouble();
}

@freezed
abstract class Activities with _$Activities {
  const factory Activities({
    required List<Activity> all,
    required DateTime dayEnds,
    required DateTime weekEnds,
  }) = _Activities;

  const Activities._();

  List<Activity> of(ActivityKind kind) => [
    for (final activity in all)
      if (activity.kind == kind) activity,
  ];

  /// The milestones, each with its tiers from the first to the last.
  List<Milestone> get milestones {
    final tiers = <String, List<Activity>>{};
    for (final activity in of(ActivityKind.milestone)) {
      (tiers[activity.metric] ??= []).add(activity);
    }
    return [
      for (final steps in tiers.values)
        Milestone(steps..sort((a, b) => a.tier.compareTo(b.tier))),
    ];
  }

  /// How many rewards can be taken now. A tier waits for the one before it.
  int readyIn(ActivityKind kind) => kind == ActivityKind.milestone
      ? milestones.where((milestone) => milestone.current.isReady).length
      : of(kind).where((activity) => activity.isReady).length;
}

/// Something that counts for good, in steps.
final class Milestone {
  const Milestone(this.tiers);

  /// From the first to the last. Never empty.
  final List<Activity> tiers;

  /// The first that wasn't collected, or the last.
  Activity get current => tiers.firstWhere(
    (activity) => !activity.claimed,
    orElse: () => tiers.last,
  );

  int get done => tiers.where((activity) => activity.claimed).length;
}

/// This month's reward calendar.
@freezed
abstract class RewardCalendar with _$RewardCalendar {
  const factory RewardCalendar({
    /// Such as `2026-12`.
    required String month,
    required int today,

    /// Rewards taken so far this month. The next one is `claims + 1`.
    required int claims,
    required bool claimedToday,
    required List<CalendarDay> days,
  }) = _RewardCalendar;

  const RewardCalendar._();

  /// The next reward, or null once all were taken.
  CalendarDay? get next => days.elementAtOrNull(claims);

  /// [next] can be taken today.
  bool get isReady => !claimedToday && next != null;

  CalendarDay? get nextRare =>
      days.skip(claims).where((day) => day.rare).firstOrNull;
}

@freezed
abstract class CalendarDay with _$CalendarDay {
  const factory CalendarDay({
    required int day,
    required Reward reward,
    required bool rare,

    /// Gems given instead when the player already has the look.
    @Default(0) int gemsIfOwned,
    @Default(false) bool owned,
  }) = _CalendarDay;
}

/// The player's invite code and what it has brought.
@freezed
abstract class Invites with _$Invites {
  const factory Invites({
    required String code,
    required bool isGuest,
    required bool canRedeem,
    required DateTime redeemUntil,
    required List<InviteStep> steps,
    required List<InvitedFriend> friends,

    /// Friends who joined, how many of them have played, and the most allowed.
    required int joined,
    required int qualified,
    required int most,
    String? invitedBy,
  }) = _Invites;
}

@freezed
abstract class InviteStep with _$InviteStep {
  const factory InviteStep({
    required String id,
    required String title,
    required Reward forInviter,
    required Reward forFriend,
  }) = _InviteStep;
}

@freezed
abstract class InvitedFriend with _$InvitedFriend {
  const factory InvitedFriend({
    required String userId,
    required String name,
    required DateTime at,
    required int games,
    required int level,
    required bool played,
    required bool leveledUp,
  }) = _InvitedFriend;
}

/// Earning: the stash, activities, calendar and invites.
abstract interface class RewardsRepository {
  Kept<Stash> stash();
  Future<Result<Reward>> collect(int stashId);

  /// Collects everything waiting, and answers with the total.
  Future<Result<Reward>> collectAll();

  Kept<Activities> activities();
  Future<Result<Reward>> collectActivity(String activityId);

  Kept<RewardCalendar> calendar();

  /// Takes the next calendar reward.
  Future<Result<CalendarDay>> collectCalendar();

  Kept<Invites> invites();
  Future<Result<Invites>> redeemInvite(String code);
}
