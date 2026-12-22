import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:game_night/features/store/box_sheets.dart';
import 'package:game_night/features/store/buy_offer.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/l10n/store_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Lucky boxes to buy.
class BoxOffers extends StatelessWidget {
  const BoxOffers(this.offers, {super.key});

  final List<StoreOffer> offers;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return TileGrid(
      columns: isLargeText(context) ? 1 : 2,
      children: [
        for (final offer in offers)
          if (_boxIn(offer) case (final kind, final count))
            Tagged(
              key: ValueKey(offer.id),
              tag: switch (offer.tag) {
                final tag? => words.offerTag(tag),
                null => null,
              },
              child: BoxCard(
                kind,
                name: words.offerTitle(offer.title),
                count: count > 1 ? '×$count' : null,
                note: leftToday(words, offer),
                action: BuyOffer(offer),
              ),
            ),
      ],
    );
  }

  static (BoxKind, int)? _boxIn(StoreOffer offer) {
    for (final kind in BoxKind.values) {
      if (offer.reward.items[kind.itemId] case final count?) {
        return (kind, count);
      }
    }
    return null;
  }
}

/// A lucky box to buy or open. Its odds are a tap away.
class BoxCard extends StatelessWidget {
  const BoxCard(
    this.kind, {
    required this.action,
    this.name,
    this.count,
    this.note,
    super.key,
  });

  final BoxKind kind;
  final String? name;
  final String? count;
  final String? note;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (_, box, _) = words.box(kind);
    return BoxTile(
      kind: kind.look,
      name: name ?? box,
      count: count,
      note: note,
      insideLabel: words.storeInside,
      insideSpoken: words.storeInsideOf(box),
      onInside: () => unawaited(showOddsSheet(context, kind)),
      action: action,
    );
  }
}

extension BoxLook on BoxKind {
  GiftBoxKind get look => switch (this) {
    BoxKind.lucky => GiftBoxKind.lucky,
    BoxKind.gold => GiftBoxKind.gold,
    BoxKind.diamond => GiftBoxKind.diamond,
  };
}
