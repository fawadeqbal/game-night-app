import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/reward_pop.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/daily/daily_notes.dart';
import 'package:game_night/features/daily/daily_progress.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Coins that were just paid. The [number] tells two apart.
typedef DailyPrize = ({int number, DailyPay pay});

/// Tells the server about finished tries as soon as there is a connection. Its
/// value is what the last one paid.
final dailySenderProvider = NotifierProvider<DailySender, DailyPrize?>(
  DailySender.new,
);

final class DailySender extends Notifier<DailyPrize?> {
  bool _isSending = false;
  bool _hasMore = false;

  @override
  DailyPrize? build() {
    ref.watch(accountProvider.select((account) => account?.id));
    if (ref.watch(isOnlineProvider) && ref.watch(isVisibleProvider)) {
      final soon = Timer(Duration.zero, () => unawaited(send()));
      ref.onDispose(soon.cancel);
    }
    return stateOrNull;
  }

  Future<void> send() async {
    if (_isSending) {
      _hasMore = true;
      return;
    }
    _isSending = true;
    try {
      do {
        _hasMore = false;
        await _sendAll();
      } while (_hasMore && ref.mounted);
    } finally {
      _isSending = false;
    }
  }

  Future<void> _sendAll() async {
    final player = ref.read(accountProvider)?.id;
    if (player == null || !ref.read(isOnlineProvider)) return;
    final notebook = ref.read(dailyNotesProvider.notifier);
    final DailyNotes(:day, :finished) = ref.read(dailyNotesProvider);
    for (final number in finished.keys.toList()..sort()) {
      final result = await ref.read(servicesProvider).dailyShot.save(day, [
        for (final shot in finished[number]!) shot.toMap(),
      ]);
      if (!ref.mounted || ref.read(accountProvider)?.id != player) return;
      switch (result) {
        case Ok(value: final pay):
          notebook.drop(day, number);
          if (pay.coins + pay.bonus > 0) {
            state = (number: (state?.number ?? 0) + 1, pay: pay);
          }
        case Err(failure: RuleFailure()):
          // Such as when its day is over.
          notebook.drop(day, number);
        case Err():
          // The next time there is a connection.
          return;
      }
    }
  }
}

/// Sends what was played without a connection, and shows the coins wherever
/// the player is by then.
class DailyHost extends ConsumerWidget {
  const DailyHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(dailySenderProvider, (before, prize) {
      if (prize == null || prize.number == before?.number) return;
      final words = AppLocalizations.of(context);
      final (:coins, :bonus) = prize.pay;
      ref
          .read(rewardPopProvider.notifier)
          .show(
            bonus > 0 ? words.dlyPaidWeek : words.dlyPaid,
            Reward(money: Money(coins: coins + bonus)),
          );
    });
    return child;
  }
}
