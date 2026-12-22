import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/economy/reward_mappers.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseRewardsRepository implements RewardsRepository {
  const SupabaseRewardsRepository(this._backend);

  final Backend _backend;

  @override
  Kept<Stash> stash() => _backend.kept(
    'stash_list',
    decode: (answer) {
      final json = asJson(answer);
      return Stash(
        waiting: asList(json['pending'], _stashItem),
        activities: asList(json['ready'], _activity, where: _knowsKind),
        recent: asList(json['recent'], _stashItem),
      );
    },
  );

  @override
  Future<Result<Reward>> collect(int stashId) =>
      _collect('stash_claim', {'p_id': stashId});

  @override
  Future<Result<Reward>> collectAll() => _collect('stash_claim_all');

  @override
  Kept<Activities> activities() => _backend.kept(
    'activity_list',
    decode: (answer) {
      final json = asJson(answer);
      return Activities(
        all: asList(json['items'], _activity, where: _knowsKind),
        dayEnds: json.time('day_ends'),
        weekEnds: json.time('week_ends'),
      );
    },
  );

  @override
  Future<Result<Reward>> collectActivity(String activityId) =>
      _collect('activity_claim', {'p_id': activityId});

  Future<Result<Reward>> _collect(String name, [Json params = const {}]) =>
      _backend.rpc(
        name,
        params: params,
        decode: (json) => rewardFromJson(asJson(json)),
      );

  @override
  Kept<RewardCalendar> calendar() => _backend.kept(
    'my_calendar',
    decode: (answer) {
      final json = asJson(answer);
      return RewardCalendar(
        month: json.text('month'),
        today: json.integer('today'),
        claims: json.integer('claims'),
        claimedToday: json.flag('claimedToday'),
        days: asList(
          json['days'],
          (row) => CalendarDay(
            day: row.integer('day'),
            reward: rewardFromJson(row),
            rare: row.flag('rare'),
            gemsIfOwned: row.integer('dupeGems'),
            owned: row.flag('owned'),
          ),
        ),
      );
    },
  );

  @override
  Future<Result<CalendarDay>> collectCalendar() => _backend.rpc(
    'calendar_claim',
    decode: (answer) {
      final json = asJson(answer);
      return CalendarDay(
        day: json.integer('day'),
        reward: rewardFromJson(json),
        rare: json.flag('rare'),
        owned: json.flag('dupe'),
      );
    },
  );

  @override
  Kept<Invites> invites() => _backend.kept('referral_info', decode: _invites);

  @override
  Future<Result<Invites>> redeemInvite(String code) => _backend.rpc(
    'referral_redeem',
    params: {'p_code': code},
    decode: _invites,
  );
}

StashItem _stashItem(Json row) => StashItem(
  id: row.integer('id'),
  at: row.time('at'),
  source: row.text('source'),
  reward: rewardFromJson(row),
  claimedAt: row.timeOrNull('claimed_at'),
);

/// Leaves out kinds from a newer server, which this app has no place for.
bool _knowsKind(Json row) =>
    ActivityKind.values.asNameMap().containsKey(row['kind']);

Activity _activity(Json row) => Activity(
  id: row.text('id'),
  kind: ActivityKind.values.byName(row.text('kind')),
  title: row.text('title'),
  icon: row.text('icon'),
  reward: rewardFromJson(row),
  tier: row.integer('tier'),
  // The stash lists only finished ones, without a goal: 0 of 0 is ready.
  goal: row.integer('goal'),
  progress: row.integer('progress'),
  claimed: row.flag('claimed'),
  metric: row.textOrNull('metric') ?? '',
);

Invites _invites(Object? answer) {
  final json = asJson(answer);
  return Invites(
    code: json.text('code'),
    isGuest: json.flag('guest'),
    canRedeem: json.flag('can_redeem'),
    redeemUntil: json.time('redeem_until'),
    invitedBy: asJsonOrNull(json['invited_by'])?.textOrNull('name'),
    steps: asList(
      json['steps'],
      (row) => InviteStep(
        id: row.text('step'),
        title: row.text('title'),
        forInviter: _stepReward(row, 'inviter'),
        forFriend: _stepReward(row, 'invitee'),
      ),
    ),
    friends: asList(
      json['friends'],
      (row) => InvitedFriend(
        userId: row.text('user_id'),
        name: row.textOrNull('name') ?? 'Player',
        at: row.time('at'),
        games: row.integer('games'),
        level: row.integer('level'),
        played: row.flag('played'),
        leveledUp: row.flag('leveled'),
      ),
    ),
    joined: json.integer('joined'),
    qualified: json.integer('qualified'),
    most: json.integer('max'),
  );
}

Reward _stepReward(Json row, String who) => rewardFromJson({
  'coins': row['${who}_coins'],
  'gems': row['${who}_gems'],
  'item': row['${who}_box'],
});
