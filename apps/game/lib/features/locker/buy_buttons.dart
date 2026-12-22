import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A way to pay for something: with coins, with gems, or either. The first tap
/// asks, the second one buys. The one way to spend outside of a game.
class BuyButtons extends ConsumerStatefulWidget {
  const BuyButtons({
    required this.coins,
    required this.gems,
    required this.onBuy,
    required this.onBought,
    this.isTight = false,
    super.key,
  });

  /// Null when it can't be paid that way.
  final int? coins;
  final int? gems;
  final Future<Result<Progress>> Function({required bool withGems}) onBuy;
  final VoidCallback onBought;
  final bool isTight;

  @override
  ConsumerState<BuyButtons> createState() => _BuyButtonsState();
}

class _BuyButtonsState extends ConsumerState<BuyButtons>
    with Submitting<BuyButtons> {
  Future<void> _buy({required bool withGems}) async {
    final toasts = ref.read(toastsProvider.notifier);
    final onBought = widget.onBought;
    if (await submit(() => widget.onBuy(withGems: withGems))) {
      onBought();
    } else if (problem case final problem?) {
      toasts.show(problem, ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final Money(:coins, :gems) =
        ref.watch(progressProvider).value?.value.balance ?? const Money();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        if (widget.coins case final price?)
          ConfirmButton(
            label: formatShort(price),
            spokenLabel: words.buyForCoins('$price'),
            confirmLabel: words.buySure,
            isTight: widget.isTight,
            kind: GameButtonKind.gold,
            icon: const CoinIcon(size: 18),
            isEnabled: !isBusy && coins >= price,
            onConfirmed: () => _buy(withGems: false),
          ),
        if (widget.gems case final price?)
          ConfirmButton(
            label: formatShort(price),
            spokenLabel: words.buyForGems('$price'),
            confirmLabel: words.buySure,
            isTight: widget.isTight,
            kind: GameButtonKind.gem,
            icon: const GemIcon(size: 18),
            isEnabled: !isBusy && gems >= price,
            onConfirmed: () => _buy(withGems: true),
          ),
      ],
    );
  }
}
