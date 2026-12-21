import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseProgressRepository implements ProgressRepository {
  const SupabaseProgressRepository(this._backend);

  final Backend _backend;

  @override
  Future<Result<Progress>> load() =>
      _backend.rpc('my_progress', decode: progressFromJson);

  @override
  Future<Result<DailyReward>> claimDaily() => _backend.rpc(
    'claim_daily',
    decode: (answer) {
      final json = asJson(answer);
      return DailyReward(
        day: json.integer('day'),
        money: moneyFromJson(json),
        xp: json.integer('xp'),
        streak: json.integer('streak'),
        freezesUsed: json.integer('freezes_used'),
      );
    },
  );

  @override
  Future<Result<Progress>> claimTopUp() =>
      _backend.rpc('claim_topup', decode: progressFromJson);

  @override
  Future<Result<Progress>> swapChallenge(String challengeId) => _backend.rpc(
    'challenge_reroll',
    params: {'p_cid': challengeId},
    decode: progressFromJson,
  );

  @override
  Future<Result<List<WalletEntry>>> wallet({int? before}) => _backend.rpc(
    'wallet_history',
    params: {'p_before': before},
    decode: (json) => asList(
      json,
      (row) => WalletEntry(
        id: row.integer('id'),
        at: row.time('at'),
        change: moneyFromJson(row),
        balance: Money(
          coins: row.integer('coins_after'),
          gems: row.integer('gems_after'),
        ),
        reason: row.textOrNull('why') ?? 'other',
      ),
    ),
  );
}

/// The `coins` and `gems` of [json].
Money moneyFromJson(Json json) =>
    Money(coins: json.integer('coins'), gems: json.integer('gems'));

/// Reads `my_progress`, which several other functions also answer with.
Progress progressFromJson(Object? answer) {
  final json = asJson(answer);
  return Progress(
    balance: moneyFromJson(json),
    xp: json.integer('xp'),
    level: json.integer('level'),
    intoLevel: json.integer('into'),
    streak: json.integer('streak'),
    bestStreak: json.integer('best_streak'),
    claimedToday: json.flag('claimed_today'),
    nextRewardDay: json['next_day'] as int?,
    freezesNeeded: json.integer('freeze_needed'),
    challenges: asList(
      json['challenges'],
      (row) => DailyChallenge(
        id: row.text('id'),
        goal: row.integer('goal'),
        progress: row.integer('progress'),
        xp: row.integer('xp'),
        coins: row.integer('coins'),
        done: row.flag('done'),
      ),
    ),
    swapsUsed: json.integer('swaps_used'),
    swapCost: SwapCost.values.byName(json.text('swap_cost')),
    canTopUp: json.flag('topup'),
    boostGames: json.integer('boost_games'),
    owned: asValues<String>(json['unlocked']).toSet(),
    items: asJson(json['items']).map((id, n) => MapEntry(id, n! as int)),
    equipped: asJson(json['equipped']).cast<String, String>(),
    today: DateTime.parse('${json.text('today')}T00:00:00Z'),
  );
}
