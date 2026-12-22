import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/reward_pop.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/time_left.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Free coins every few hours, or when the next ones come.
class FreeGift extends ConsumerStatefulWidget {
  const FreeGift(this.store, {super.key});

  final Store store;

  @override
  ConsumerState<FreeGift> createState() => _FreeGiftState();
}

class _FreeGiftState extends ConsumerState<FreeGift> with Submitting<FreeGift> {
  Future<void> _take() async {
    final pops = ref.read(rewardPopProvider.notifier);
    final toasts = ref.read(toastsProvider.notifier);
    final title = AppLocalizations.of(context).storeGift;
    final reward = Reward(money: Money(coins: widget.store.giftCoins));
    if (await submit(ref.read(servicesProvider).store.takeGift)) {
      pops.show(title, reward);
    } else if (problem case final problem?) {
      toasts.show(problem, ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) => TimeLeft(
    widget.store.giftReadyAt,
    builder: (context, left) {
      final words = AppLocalizations.of(context);
      final isReady = left == Duration.zero;
      return OfferRow(
        look: isReady ? OfferLook.gold : OfferLook.card,
        emoji: '🎁',
        title: words.storeGift,
        detail: isReady
            ? words.storeGiftReady('${widget.store.giftCoins}')
            : words.storeGiftNext(words.waitFor(left)),
        action: isReady
            ? GameButton(
                label: words.storeClaim,
                kind: GameButtonKind.primary,
                fullWidth: true,
                busyLabel: isBusy ? words.pleaseWait : null,
                onPressed: _take,
              )
            : null,
      );
    },
  );
}
