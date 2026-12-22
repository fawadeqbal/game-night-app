import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseProgressRepository implements ProgressRepository {
  const SupabaseProgressRepository(this._backend);

  final Backend _backend;

  @override
  Kept<Progress> mine() =>
      _backend.kept('my_progress', decode: progressFromJson);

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
  Future<Result<LuckyPlay>> startLucky() =>
      _backend.rpc('lucky_start', decode: luckyFromJson);

  @override
  Future<Result<LuckyPlay>> rollLucky(String playId, Set<int> kept) =>
      _backend.rpc(
        'lucky_reroll',
        params: {
          'p_id': playId,
          'p_keep': [for (var i = 0; i < 3; i++) kept.contains(i)],
        },
        decode: luckyFromJson,
      );

  @override
  Future<Result<LuckyPlay>> cashLucky(String playId) => _backend.rpc(
    'lucky_cash',
    params: {'p_id': playId},
    decode: luckyFromJson,
  );

  @override
  Stream<List<WalletEntry>> watchWallet() => _backend.copies!.inbox
      .watchWallet()
      .map((rows) => [for (final row in rows) _walletEntry(row.body)]);

  @override
  Future<Result<List<WalletEntry>>> wallet({int? before}) async =>
      (await walletPage(before: before))
          .map((rows) => asList(rows, _walletEntry));

  /// The same page as the server sent it, for the sync.
  Future<Result<List<Json>>> walletPage({int? before}) => _backend.rpc(
    'wallet_history',
    params: {'p_before': before},
    decode: (json) => asList(json, (row) => row),
  );
}

WalletEntry _walletEntry(Json row) => WalletEntry(
  id: row.integer('id'),
  at: row.time('at'),
  change: moneyFromJson(row),
  balance: Money(
    coins: row.integer('coins_after'),
    gems: row.integer('gems_after'),
  ),
  reason: row.textOrNull('why') ?? 'other',
);

/// The `coins` and `gems` of [json].
Money moneyFromJson(Json json) =>
    Money(coins: json.integer('coins'), gems: json.integer('gems'));

/// A play of the Lucky dice.
LuckyPlay luckyFromJson(Object? answer) {
  final json = asJson(answer);
  final isDone = json.flag('done');
  final prize = asJson(isDone ? json['prize'] : json['preview']);
  return LuckyPlay(
    id: json.text('id'),
    dice: [for (final face in json['dice']! as List) (face as num).toInt()],
    rollsLeft: json.integer('rerolls'),
    hand: LuckyHand.values.asNameMap()[prize['kind']] ?? LuckyHand.none,
    reward: Reward(
      money: moneyFromJson(prize),
      items: {
        // Until it is cashed in, this only says that there will be one.
        if (prize['item'] case final String item) item: 1,
      },
    ),
    isDone: isDone,
    playsLeft: json.integer('plays_left'),
  );
}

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
    luckyLeft: json['lucky_left'] as int? ?? 0,
    lucky: json['lucky'] == null ? null : luckyFromJson(json['lucky']),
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
