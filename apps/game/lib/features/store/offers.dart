import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/reward_view.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/store/buy_offer.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/l10n/store_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Piles of coins or gems.
class PileOffers extends StatelessWidget {
  const PileOffers(this.offers, {super.key});

  final List<StoreOffer> offers;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return TileGrid(
      columns: isLargeText(context) ? 1 : 3,
      children: [
        for (final offer in offers)
          Tagged(
            key: ValueKey(offer.id),
            tag: _tag(words, offer),
            child: LookTile(
              picture: PilePicture(
                offer.icon,
                coins: offer.reward.money.coins,
                gems: offer.reward.money.gems,
              ),
              name: words.offerTitle(offer.title),
              note: leftToday(words, offer) ?? '',
              isPopular: offer.tag != null,
              actions: [BuyOffer(offer, isTight: !isLargeText(context))],
            ),
          ),
      ],
    );
  }
}

/// A few things together for less.
class BundleOffer extends StatelessWidget {
  const BundleOffer(this.offer, {super.key});

  final StoreOffer offer;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return Tagged(
      tag: _tag(words, offer),
      alignment: AlignmentDirectional.topStart,
      child: OfferRow(
        look: OfferLook.hero,
        emoji: offer.icon,
        title: words.offerTitle(offer.title),
        action: BuyOffer(offer),
        child: RewardView(offer.reward, isOnDark: true),
      ),
    );
  }
}

/// An item, with how many the player has.
class ItemOffer extends ConsumerWidget {
  const ItemOffer(this.offer, {super.key});

  final StoreOffer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final mine = ref.watch(progressProvider).value?.value.items ?? const {};
    final id = offer.reward.items.keys.firstOrNull ?? '';
    return Tagged(
      tag: _tag(words, offer),
      alignment: AlignmentDirectional.topStart,
      child: OfferRow(
        emoji: offer.icon,
        count: '×${mine[id] ?? 0}',
        title: words.offerTitle(offer.title),
        detail: words.thing(id).$3,
        action: BuyOffer(offer),
      ),
    );
  }
}

String? _tag(AppLocalizations words, StoreOffer offer) => switch (offer.tag) {
  final tag? => words.offerTag(tag),
  null => null,
};
