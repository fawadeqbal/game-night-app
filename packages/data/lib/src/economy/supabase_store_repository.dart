import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/economy/reward_mappers.dart';
import 'package:gn_data/src/progress/supabase_progress_repository.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseStoreRepository implements StoreRepository {
  const SupabaseStoreRepository(this._backend);

  final Backend _backend;

  @override
  Kept<Store> store() => _backend.kept(
    'store',
    decode: (answer) {
      final json = asJson(answer);
      final gift = asJson(json['gift']);
      return Store(
        offers: asList(json['offers'], _offer),
        deals: asList(
          json['deals'],
          (row) => StoreDeal(
            look: _look(row),
            price: row.integer('price'),
            was: row.integer('was'),
            owned: row.flag('owned'),
          ),
        ),
        dealsEnd: json.time('deals_end'),
        giftCoins: gift.integer('coins'),
        giftReadyAt: gift.time('ready_at'),
        rerollGems: json.integer('reroll_gems'),
      );
    },
  );

  @override
  Kept<PriceList> prices() => _backend.kept(
    'game_prices',
    decode: (answer) {
      final json = asJson(answer);
      return PriceList(
        looks: Map.fromEntries(
          asList(
            json['looks'],
            (row) => MapEntry(
              _look(row),
              LookPrice(
                retired: row.flag('off'),
                coins: row['price'] as int?,
                gems: row['gems'] as int?,
                level: row['lvl'] as int?,
              ),
            ),
          ),
        ),
        items: asJson(json['items']).map((id, value) {
          final price = asJson(value);
          return MapEntry(id, (
            coins: price['coins'] as int?,
            gems: price['gems'] as int?,
          ));
        }),
        dailyCoins: asValues(json['daily']),
        daySevenGems: json.integer('day7Gems'),
        coinsPerGame: json.integer('gameCoins'),
        coinsPerWin: json.integer('winCoins'),
        allChallengesGems: json.integer('allChallengesGems'),
      );
    },
  );

  @override
  Kept<Map<BoxKind, List<BoxOdds>>> boxOdds() => _backend.kept(
    'box_odds',
    decode: (answer) {
      final json = asJson(answer);
      return {
        for (final box in BoxKind.values)
          box: asList(
            json[box.itemId],
            (row) => BoxOdds(
              prize: row.text('prize'),
              percent: (row['pct']! as num).toDouble(),
              reward: rewardFromJson(row),
            ),
          ),
      };
    },
  );

  @override
  Future<Result<Progress>> buyOffer(String offerId) =>
      _change('store_buy', {'p_offer': offerId});

  @override
  Future<Result<Progress>> buyDeal(LookId look) =>
      _change('store_buy', {'p_offer': 'deal:$look'});

  @override
  Future<Result<Progress>> buyLook(LookId look, {bool withGems = false}) =>
      _change(withGems ? 'shop_buy_gems' : 'shop_buy', _lookParams(look));

  @override
  Future<Result<Progress>> buyItem(
    String itemId, {
    bool withGems = false,
    int count = 1,
  }) => _change('item_buy', {
    'p_item': itemId,
    'p_with': withGems ? 'gems' : 'coins',
    'p_qty': count,
  });

  @override
  Future<Result<Progress>> swapGemsForCoins({int packs = 1}) =>
      _change('gems_to_coins', {'p_packs': packs});

  @override
  Future<Result<Progress>> takeGift() => _change('store_gift');

  @override
  Future<Result<Progress>> useItem(String itemId) =>
      _change('item_use', {'p_item': itemId});

  @override
  Future<void> wear(LookId look) => _backend.act(
    'shop_equip',
    _lookParams(look),
    show: (copies) => copies.edit('my_progress', (body) {
      final progress = asJson(body);
      return {
        ...progress,
        'equipped': {...asJson(progress['equipped']), look.kind: look.id},
      };
    }),
  );

  @override
  Future<Result<OpenedBox>> openBox(BoxKind box) => _backend.rpc(
    'box_open',
    params: {'p_box': box.itemId},
    decode: (answer) {
      final json = asJson(answer);
      final prize = asJson(json['prize']);
      final reward = rewardFromJson(prize);
      return OpenedBox(
        // A look is its own kind and id here, not one text.
        reward: prize['prize'] == 'look'
            ? reward.copyWith(look: _look(prize))
            : reward,
        progress: progressFromJson(json['progress']),
        note: prize.textOrNull('note'),
      );
    },
  );

  Future<Result<Progress>> _change(String name, [Json params = const {}]) =>
      _backend.rpc(name, params: params, decode: progressFromJson);
}

Json _lookParams(LookId look) => {'p_kind': look.kind, 'p_id': look.id};

LookId _look(Json row) => LookId(row.text('kind'), row.text('id'));

StoreOffer _offer(Json row) => StoreOffer(
  id: row.text('id'),
  section: row.text('sect'),
  title: row.text('title'),
  icon: row.text('icon'),
  cost: Money(coins: row.integer('cost_coins'), gems: row.integer('cost_gems')),
  reward: rewardFromJson(row),
  once: row.flag('once'),
  left: row['left'] as int?,
  tag: row.textOrNull('tag'),
);
