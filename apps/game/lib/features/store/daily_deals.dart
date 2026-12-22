import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/time_left.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/locker/buy_buttons.dart';
import 'package:game_night/features/locker/look_grid.dart';
import 'package:game_night/features/locker/look_picture.dart';
import 'package:game_night/features/locker/try_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

class DealsHeading extends StatelessWidget {
  const DealsHeading(this.ends, {super.key});

  final DateTime ends;

  @override
  Widget build(BuildContext context) => TimeLeft(
    ends,
    builder: (context, left) {
      final words = AppLocalizations.of(context);
      return FeltHeading(
        words.storeDailyDeals,
        detail: words.storeEndsIn(words.waitFor(left)),
      );
    },
  );
}

/// Today's looks for less.
class DailyDeals extends ConsumerWidget {
  const DailyDeals(this.deals, {super.key});

  final List<StoreDeal> deals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final store = ref.read(servicesProvider).store;
    final toasts = ref.read(toastsProvider.notifier);
    return TileGrid(
      columns: lockerColumns(context),
      children: [
        for (final StoreDeal(:look, :price, :was, :owned) in deals)
          if (LookKind.values.asNameMap()[look.kind] case final kind?)
            Tagged(
              key: ValueKey(look),
              tag: words.storePercentOff(
                '${((1 - price / was) * 100).round()}',
              ),
              child: LookTile(
                picture: LookPicture(kind, look.id),
                name: words.nameOfLook(look),
                note: words.lookKind(kind),
                tryLabel: words.lookTry(words.nameOfLook(look)),
                onTry: () => unawaited(showTrySheet(context, kind, look.id)),
                actions: [
                  WasPrice(was, spokenLabel: words.storeWas('$was')),
                  if (owned)
                    LookState(words.lookYours)
                  else
                    BuyButtons(
                      coins: price,
                      gems: null,
                      onBuy: ({required withGems}) => store.buyDeal(look),
                      onBought: () =>
                          toasts.show(words.storeUseInLocker, ToastKind.ok),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}
