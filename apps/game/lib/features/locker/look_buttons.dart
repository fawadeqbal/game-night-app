import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/locker/buy_buttons.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What can be done with a look: buy it, use it, or nothing yet.
class LookButtons extends ConsumerWidget {
  const LookButtons(this.item, {super.key});

  final LockerLook item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final LockerLook(:kind, :look, :coins, :gems) = item;
    final store = ref.read(servicesProvider).store;
    final toasts = ref.read(toastsProvider.notifier);
    if (item.isInUse) return LookState(words.lookInUse);
    if (item.isOwned) {
      return kind.isWorn
          ? GameButton(
              label: words.lookUse,
              kind: GameButtonKind.secondary,
              fullWidth: true,
              // It shows at once, and reaches the server when it can.
              onPressed: () => unawaited(store.wear(look)),
            )
          : LookState(words.lookYours);
    }
    if (coins == null && gems == null) {
      return LookState.locked(
        words.lookLocked(howToGet(words, item)),
        icon: const GameIcon(GameIcons.lock),
      );
    }
    return BuyButtons(
      coins: coins,
      gems: gems,
      onBuy: ({required withGems}) => store.buyLook(look, withGems: withGems),
      onBought: () {
        if (kind.isWorn) unawaited(store.wear(look));
        toasts.show(
          kind.isWorn ? words.lookBought : words.stickersBought,
          ToastKind.ok,
        );
      },
    );
  }
}

/// What it takes, besides paying.
String howToGet(AppLocalizations words, LockerLook item) => [
  if (item.level case final level?) words.priceFreeAt('$level'),
  if (item.quest case final quest?) words.lookQuest(quest),
].join('. ');

/// Under the name of a look.
String lookNote(AppLocalizations words, LockerLook item) =>
    switch ((item.kind, item.id)) {
      (LookKind.sound, 'classic') => words.soundClassicNote,
      (LookKind.sound, 'arcade') => words.soundArcadeNote,
      (LookKind.sound, 'chimes') => words.soundChimesNote,
      _ when item.isOwned => '',
      _ => howToGet(words, item),
    };
