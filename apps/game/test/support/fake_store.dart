import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_kept.dart';

final class FakeStore extends Fake implements StoreRepository {
  final keptPrices = FakeKept<PriceList>();
  final keptStore = FakeKept<Store>();
  final keptOdds = FakeKept<Map<BoxKind, List<BoxOdds>>>();

  /// What the next box gives.
  OpenedBox? box;

  /// Each call, such as `look dice gold gems`.
  final done = <String>[];

  /// What the player has after buying something.
  Progress? after;

  /// What the next call fails with.
  Failure? failure;

  @override
  Kept<PriceList> prices() => keptPrices;

  @override
  Kept<Store> store() => keptStore;

  @override
  Kept<Map<BoxKind, List<BoxOdds>>> boxOdds() => keptOdds;

  @override
  Future<Result<OpenedBox>> openBox(BoxKind kind) async {
    done.add('open ${kind.name}');
    final failure = this.failure;
    this.failure = null;
    return failure == null ? Ok(box!) : Err(failure);
  }

  @override
  Future<Result<Progress>> buyOffer(String offerId) =>
      _answer('offer $offerId');

  @override
  Future<Result<Progress>> buyDeal(LookId look) =>
      _answer('deal ${look.kind} ${look.id}');

  @override
  Future<Result<Progress>> takeGift() => _answer('gift');

  Future<Result<Progress>> _answer(String call) async {
    done.add(call);
    // Long enough to see the button wait.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final failure = this.failure;
    this.failure = null;
    return failure == null ? Ok(after!) : Err(failure);
  }

  static String _paid(bool withGems) => withGems ? 'gems' : 'coins';

  @override
  Future<Result<Progress>> buyLook(LookId look, {bool withGems = false}) =>
      _answer('look ${look.kind} ${look.id} ${_paid(withGems)}');

  @override
  Future<Result<Progress>> buyItem(
    String itemId, {
    bool withGems = false,
    int count = 1,
  }) => _answer('item $itemId ${_paid(withGems)}');

  @override
  Future<Result<Progress>> useItem(String itemId) => _answer('use $itemId');

  @override
  Future<Result<Progress>> swapGemsForCoins({int packs = 1}) =>
      _answer('swap $packs');

  @override
  Future<void> wear(LookId look) async =>
      done.add('wear ${look.kind} ${look.id}');
}
