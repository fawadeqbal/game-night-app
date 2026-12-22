import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_kept.dart';

final class FakeStore extends Fake implements StoreRepository {
  final keptPrices = FakeKept<PriceList>();

  /// Each call, such as `look dice gold gems`.
  final done = <String>[];

  /// What the player has after buying something.
  Progress? after;

  /// What the next call fails with.
  Failure? failure;

  @override
  Kept<PriceList> prices() => keptPrices;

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
