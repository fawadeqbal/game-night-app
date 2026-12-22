import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/reward_pop.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/locker/buy_buttons.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/store_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The button to buy an offer, or when it can be bought again.
class BuyOffer extends ConsumerWidget {
  const BuyOffer(this.offer, {this.isTight = false, super.key});

  final StoreOffer offer;
  final bool isTight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final StoreOffer(:id, :title, :cost, :reward, :left, :once) = offer;
    if (left == 0) {
      return GameButton(
        label: once ? words.storeBought : words.storeTomorrow,
        kind: GameButtonKind.soft,
        fullWidth: true,
        isTight: isTight,
        onPressed: null,
      );
    }
    final pops = ref.read(rewardPopProvider.notifier);
    return BuyButtons(
      isTight: isTight,
      coins: cost.gems > 0 ? null : cost.coins,
      gems: cost.gems > 0 ? cost.gems : null,
      onBuy: ({required withGems}) =>
          ref.read(servicesProvider).store.buyOffer(id),
      onBought: () => pops.show(words.offerTitle(title), reward),
    );
  }
}

/// How often it can still be bought today. Null when there is no end to it.
String? leftToday(AppLocalizations words, StoreOffer offer) =>
    switch (offer.left) {
      final left? when left > 0 && !offer.once => words.storeLeftToday('$left'),
      _ => null,
    };
