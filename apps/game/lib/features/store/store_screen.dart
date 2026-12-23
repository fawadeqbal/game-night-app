import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/features/locker/balance.dart';
import 'package:game_night/features/store/box_offers.dart';
import 'package:game_night/features/store/daily_deals.dart';
import 'package:game_night/features/store/free_gift.dart';
import 'package:game_night/features/store/offers.dart';
import 'package:game_night/features/store/store_copies.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The parts of the shop, in the order they are shown. The server and links
/// know them by [name].
enum StorePart { deals, boxes, coins, gems, bundles, items }

/// What is for sale today, with coins and gems.
class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen(this.address, {super.key});

  /// The part to open at, such as `coins`.
  final String? address;

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  /// Where a part ends up on the screen: right under the bar.
  static const double _top = .12;

  final _parts = {for (final part in StorePart.values) part: GlobalKey()};

  /// The part a link asked for, until it was shown.
  late StorePart? _asked = StorePart.values.asNameMap()[widget.address];

  void _go(StorePart part, {bool atOnce = false}) {
    final there = _parts[part]!.currentContext;
    if (there == null) return;
    unawaited(
      Scrollable.ensureVisible(
        there,
        alignment: _top,
        duration: atOnce ? Duration.zero : Motion.of(there).fade,
        curve: Curves.easeOut,
      ),
    );
  }

  void _showAsked() {
    final asked = _asked;
    if (asked == null) return;
    _asked = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _go(asked, atOnce: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    return GamePage(
      title: words.titleShop,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      actions: const [BalanceButton()],
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(storeProvider.notifier).refresh(),
      ]),
      child: CopyArea<Store>(
        storeProvider,
        icon: GameIcons.ecoicCart,
        builder: (store) {
          final isAsked = _asked != null;
          _showAsked();
          return LongColumn.page(
            // A link to one part needs all of them there.
            isWaiting: !isAsked,
            spacing: Space.x14,
            children: [
              ScrollPills<StorePart?>(
                options: {
                  for (final part in StorePart.values)
                    if (part == StorePart.deals || _has(store, part))
                      part: _name(words, part),
                },
                value: null,
                onChanged: (part) => _go(part!),
              ),
              FreeGift(store),
              for (final part in StorePart.values)
                if (part == StorePart.deals || _has(store, part))
                  KeyedSubtree(
                    key: _parts[part],
                    child: _Part(part, store, isWaiting: !isAsked),
                  ),
              NavCard(
                icon: GameIcons.kindDice,
                title: words.storeLooks,
                detail: LookKind.values.map(words.lookKind).join(', '),
                onPressed: () => navigation.open(AppScreen.shop.path),
              ),
              FeltNote(words.storePlayMoney),
            ],
          );
        },
      ),
    );
  }

  static bool _has(Store store, StorePart part) =>
      store.offers.any((offer) => offer.section == part.name);

  static String _name(AppLocalizations words, StorePart part) => switch (part) {
    StorePart.deals => words.storeDeals,
    StorePart.boxes => words.storeBoxes,
    StorePart.coins => words.coins,
    StorePart.gems => words.gems,
    StorePart.bundles => words.storeBundles,
    StorePart.items => words.kindItems,
  };
}

class _Part extends StatelessWidget {
  const _Part(this.part, this.store, {required this.isWaiting});

  final StorePart part;
  final Store store;
  final bool isWaiting;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final offers = [
      for (final offer in store.offers)
        if (offer.section == part.name) offer,
    ];
    Widget toInventory(String label) => FeltPill(
      label: label,
      icon: const GameIcon(GameIcons.kindItems),
      onPressed: () => AppNavigation.of(context).open(AppScreen.inventory.path),
    );
    return LongColumn.page(
      isWaiting: isWaiting,
      spacing: Space.x14,
      children: switch (part) {
        StorePart.deals => [
          DealsHeading(store.dealsEnd),
          DailyDeals(store.deals),
        ],
        StorePart.boxes => [
          FeltHeading(
            words.storeLuckyBoxes,
            trailing: toInventory(words.storeOpenYours),
          ),
          BoxOffers(offers),
        ],
        StorePart.coins => [
          FeltHeading(words.coins, detail: words.storeWithGems),
          PileOffers(offers),
        ],
        StorePart.gems => [
          FeltHeading(words.gems, detail: words.storeWithCoins),
          PileOffers(offers),
          FeltNote(words.storeGemsNote),
        ],
        StorePart.bundles => [
          FeltHeading(words.storeBundles),
          for (final offer in offers) BundleOffer(offer),
        ],
        StorePart.items => [
          FeltHeading(
            words.kindItems,
            trailing: toInventory(words.titleInventory),
          ),
          for (final offer in offers) ItemOffer(offer),
        ],
      },
    );
  }
}
