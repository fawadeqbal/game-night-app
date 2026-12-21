import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/economy/reward.dart';
import 'package:gn_domain/src/kept.dart';
import 'package:gn_domain/src/progress/progress.dart';

part 'store.freezed.dart';

/// The shop today.
@freezed
abstract class Store with _$Store {
  const factory Store({
    required List<StoreOffer> offers,
    required List<StoreDeal> deals,
    required DateTime dealsEnd,

    /// Coins in the free gift, and when it can be taken.
    required int giftCoins,
    required DateTime giftReadyAt,

    /// Gems for a re-roll in a game.
    required int rerollGems,
  }) = _Store;
}

@freezed
abstract class StoreOffer with _$StoreOffer {
  const factory StoreOffer({
    required String id,

    /// Where it sits: `boxes`, `bundles`, `gems`, `coins` or `items`.
    required String section,
    required String title,
    required String icon,
    required Money cost,
    required Reward reward,

    /// Can be bought only once, ever.
    required bool once,

    /// How many more can be bought today. Null for no limit.
    int? left,

    /// A few words on a ribbon, such as "Save 20%".
    String? tag,
  }) = _StoreOffer;
}

/// A look at a lower price, for today.
@freezed
abstract class StoreDeal with _$StoreDeal {
  const factory StoreDeal({
    required LookId look,
    required int price,
    required int was,
    required bool owned,
  }) = _StoreDeal;
}

/// What everything costs and pays. The team can change these at any time.
@freezed
abstract class PriceList with _$PriceList {
  const factory PriceList({
    required Map<LookId, LookPrice> looks,

    /// By item id. A null price can't be paid that way.
    required Map<String, ({int? coins, int? gems})> items,

    /// Coins for day 1 to 7 of the daily reward.
    required List<int> dailyCoins,
    required int daySevenGems,
    required int coinsPerGame,
    required int coinsPerWin,

    /// Gems for finishing all of a day's challenges.
    required int allChallengesGems,
  }) = _PriceList;
}

@freezed
abstract class LookPrice with _$LookPrice {
  const factory LookPrice({
    /// Not sold any more. Players who have it keep it.
    required bool retired,

    /// Null when it can't be bought with coins.
    int? coins,
    int? gems,

    /// The level that unlocks it.
    int? level,
  }) = _LookPrice;
}

enum BoxKind {
  lucky('box_lucky'),
  gold('box_gold'),
  diamond('box_diamond');

  const BoxKind(this.itemId);

  /// Its id among the player's items.
  final String itemId;
}

@freezed
abstract class BoxOdds with _$BoxOdds {
  const factory BoxOdds({
    required String prize,
    required double percent,
    required Reward reward,
  }) = _BoxOdds;
}

@freezed
abstract class OpenedBox with _$OpenedBox {
  const factory OpenedBox({
    required Reward reward,
    required Progress progress,

    /// Why the prize is coins instead, when it is.
    String? note,
  }) = _OpenedBox;
}

/// Spending: the shop, items, looks and boxes. Purchases answer with the
/// player's new [Progress].
abstract interface class StoreRepository {
  Kept<Store> store();
  Kept<PriceList> prices();
  Kept<Map<BoxKind, List<BoxOdds>>> boxOdds();

  Future<Result<Progress>> buyOffer(String offerId);
  Future<Result<Progress>> buyDeal(LookId look);
  Future<Result<Progress>> buyLook(LookId look, {bool withGems = false});
  Future<Result<Progress>> buyItem(
    String itemId, {
    bool withGems = false,
    int count = 1,
  });
  Future<Result<Progress>> swapGemsForCoins({int packs = 1});
  Future<Result<Progress>> takeGift();

  /// Starts an item that needs starting, such as a boost.
  Future<Result<Progress>> useItem(String itemId);

  /// Puts [look] on. Goes through the `Outbox`.
  Future<void> wear(LookId look);

  Future<Result<OpenedBox>> openBox(BoxKind box);
}
