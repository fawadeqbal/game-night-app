import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/l10n/wallet_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What this phone keeps of the wallet, newest first.
final walletProvider = StreamProvider.autoDispose<List<WalletEntry>>((ref) {
  ref.watch(accountProvider.select((account) => account?.id));
  return ref.watch(servicesProvider).progress.watchWallet();
});

/// Every coin and gem in and out, each day on a card of its own.
class WalletHistory extends ConsumerStatefulWidget {
  const WalletHistory({super.key});

  @override
  ConsumerState<WalletHistory> createState() => _WalletHistoryState();
}

class _WalletHistoryState extends ConsumerState<WalletHistory> {
  static const _page = 30;

  int _shown = _page;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final all = ref.watch(walletProvider).value;
    if (all == null) return const LoadingArea(height: 140);
    if (all.isEmpty) return FeltNote(words.walletHistoryNone);
    final now = ref.watch(servicesProvider).clock.now();
    final days = words.byDay(all.take(_shown), (entry) => entry.at, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x14,
      children: [
        for (final MapEntry(key: day, value: entries) in days.entries)
          GameCard(
            key: ValueKey(day),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x10,
              children: [
                SectionTitle(day),
                for (final entry in entries)
                  _Entry(entry, key: ValueKey(entry.id)),
              ],
            ),
          ),
        if (all.length > _shown)
          FeltButtonRow([
            FeltButton(
              label: words.walletOlder,
              onPressed: () => setState(() => _shown += _page),
            ),
          ]),
      ],
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry(this.entry, {super.key});

  final WalletEntry entry;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (emoji, why) = words.walletReason(entry.reason);
    final Money(:coins, :gems) = entry.change;
    return WalletRow(
      emoji: emoji,
      title: why,
      when: words.timeOfDay(entry.at),
      coins: coins,
      gems: gems,
      spokenAmounts: [
        if (coins != 0)
          '${coins > 0 ? '+' : '-'}${coins.abs()} ${words.rewardCoins}',
        if (gems != 0)
          '${gems > 0 ? '+' : '-'}${gems.abs()} ${words.rewardGems}',
      ].join(', '),
    );
  }
}
