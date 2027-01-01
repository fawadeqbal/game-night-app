import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/locker/locker_copies.dart';
import 'package:game_night/features/wallet/wallet_history.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The player's coins and gems, ways to get more, and where they went.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final progress = ref.watch(progressProvider).value?.value;
    FeltButton link(AppScreen screen, String label, GameIconData icon) =>
        FeltButton(
          label: label,
          icon: GameIcon(icon),
          onPressed: () => navigation.open(screen.path),
        );
    return GamePage(
      title: words.titleWallet,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      onRefresh: () => refreshAll(ref),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          if (progress == null)
            const LoadingArea(height: 140)
          else ...[
            _Balance(progress.balance),
            _GetCoins(progress),
          ],
          FeltButtonRow([
            link(
              AppScreen.inventory,
              words.titleInventory,
              GameIcons.kindItems,
            ),
            link(AppScreen.shop, words.titleLocker, GameIcons.kindDice),
          ]),
          FeltButtonRow([
            link(AppScreen.store, words.titleShop, GameIcons.ecoicCart),
            link(AppScreen.stash, words.titleStash, GameIcons.ecoicChest),
          ]),
          FeltButtonRow([
            FeltButton(
              label: words.earnTitle,
              icon: const GameIcon(GameIcons.help),
              onPressed: () => unawaited(_showWaysToEarn(context)),
            ),
          ]),
          FeltHeading(words.walletHistory),
          const WalletHistory(),
        ],
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance(this.balance);

  final Money balance;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final Money(:coins, :gems) = balance;
    return TileGrid(
      columns: 2,
      children: [
        BalanceCard.coins(
          amount: formatShort(coins),
          label: words.coins,
          spokenLabel: '$coins ${words.rewardCoins}',
        ),
        BalanceCard.gems(
          amount: formatShort(gems),
          label: words.gems,
          spokenLabel: '$gems ${words.rewardGems}',
        ),
      ],
    );
  }
}

/// The free top-up when it is there, and gems for coins.
class _GetCoins extends ConsumerStatefulWidget {
  const _GetCoins(this.progress);

  final Progress progress;

  @override
  ConsumerState<_GetCoins> createState() => _GetCoinsState();
}

class _GetCoinsState extends ConsumerState<_GetCoins>
    with Submitting<_GetCoins> {
  /// What the server asks for a pack of coins.
  static const _gems = 10;

  Future<void> _get(
    Future<Result<Progress>> Function() ask,
    String done,
  ) async {
    final toasts = ref.read(toastsProvider.notifier);
    if (await submit(ask)) {
      toasts.show(done, ToastKind.ok);
    } else if (problem case final problem?) {
      toasts.show(problem, ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final services = ref.read(servicesProvider);
    final Progress(:canTopUp, :balance) = widget.progress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x12,
      children: [
        if (canTopUp)
          GameButton(
            label: words.walletTopUp,
            kind: GameButtonKind.gold,
            fullWidth: true,
            icon: const CoinIcon(size: 22),
            onPressed: isBusy
                ? null
                : () =>
                      _get(services.progress.claimTopUp, words.walletToppedUp),
          ),
        ConfirmButton(
          label: words.walletSwap,
          confirmLabel: words.walletSwapSure,
          kind: GameButtonKind.gem,
          icon: const GemIcon(size: 22),
          isEnabled: !isBusy && balance.gems >= _gems,
          onConfirmed: () =>
              _get(services.store.swapGemsForCoins, words.walletSwapped),
        ),
      ],
    );
  }
}

Future<void> _showWaysToEarn(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _WaysToEarn());

class _WaysToEarn extends ConsumerWidget {
  const _WaysToEarn();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final prices = ref.watch(pricesProvider).value;
    return GameSheet(
      title: words.earnTitle,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          PerkList([
            if (prices != null)
              words.earnGames(
                '${prices.coinsPerGame}',
                '${prices.coinsPerWin}',
              ),
            if (ref
                .watch(configProvider)
                .isOn(GameKind.ticTacToe, PlayMode.room))
              words.earnTicTacToe,
            words.earnDaily,
            words.earnPot,
            if (prices != null)
              words.earnLevels(
                '${prices.allChallengesGems}',
                '${prices.daySevenGems}',
              ),
            words.earnTournaments,
            words.earnLucky,
            words.earnTopUp,
            words.earnActivities,
          ]),
          SmallNote(words.earnPlayMoney),
        ],
      ),
    );
  }
}
