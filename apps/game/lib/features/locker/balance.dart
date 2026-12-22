import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// `.wallink`: what the player has, in the bar of a page to spend it on. A tap
/// opens the wallet.
class BalanceButton extends ConsumerWidget {
  const BalanceButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final Money(:coins, :gems) =
        ref.watch(progressProvider).value?.value.balance ?? const Money();
    return Pressable(
      label:
          '${words.titleWallet}. $coins ${words.rewardCoins}, '
          '$gems ${words.rewardGems}',
      onTap: () => AppNavigation.of(context).open(AppScreen.wallet.path),
      builder: (context, {required pressed}) => SizedBox(
        height: HitTarget.button,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.x4,
          children: [
            AmountChip(amount: coins, isSmall: true),
            AmountChip(amount: gems, kind: AmountChipKind.gems, isSmall: true),
          ],
        ),
      ),
    );
  }
}
