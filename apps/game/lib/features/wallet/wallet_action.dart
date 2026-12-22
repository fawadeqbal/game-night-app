import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// What the player has, wherever it matters. A tap opens the wallet.
class WalletAction extends ConsumerWidget {
  const WalletAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(progressProvider).value?.value.balance;
    if (balance == null) return const SizedBox.shrink();
    return WalletButton(
      coins: balance.coins,
      gems: balance.gems,
      label: AppLocalizations.of(context)
          .walletHas(balance.coins, balance.gems),
      onPressed: () => AppNavigation.of(context).open(AppScreen.wallet.path),
    );
  }
}
