import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/time_left.dart';
import 'package:game_night/features/daily/daily_board.dart';
import 'package:game_night/features/daily/daily_gate.dart';
import 'package:game_night/features/daily/daily_notes.dart';
import 'package:game_night/features/daily/daily_progress.dart';
import 'package:game_night/features/daily/daily_today.dart';
import 'package:game_night/features/daily/daily_words.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The page of the Daily Shot: today's board, how the player did, who else
/// solved it, and the answer of the day before.
class DailyScreen extends ConsumerWidget {
  const DailyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final daily = ref.watch(dailyProvider);
    final today = daily?.today;
    void open(String part) =>
        navigation.open(AppScreen.dailyShot.location(part));
    final String? play;
    if (daily == null || !daily.canPlay) {
      play = null;
    } else if (ref.watch(
      dailyNotesProvider.select(
        (notes) => notes.day == today!.day && notes.open.isNotEmpty,
      ),
    )) {
      play = words.dlyGoOn;
    } else {
      play = daily.tries.isEmpty ? words.dlyPlay : words.trnAgain;
    }
    final detail = play == null ? null : words.dlyTriesLeft(daily!.triesLeft);
    return GamePage(
      title: words.titleDaily,
      onBack: navigation.back,
      actions: const [WalletAction()],
      maxWidth: GamePage.mid,
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(dailyCopyProvider.notifier).refresh(),
        if (today != null)
          ref.read(dailyBoardProvider(today.day).notifier).refresh(),
      ]),
      dock: play == null
          ? null
          : ActionDock(
              child: DockButton(
                label: play,
                detail: Text(detail!),
                detailLabel: detail,
                onPressed: () => open(DailyGate.play),
              ),
            ),
      child: CopyArea(
        dailyCopyProvider,
        icon: GameIcons.playHand,
        builder: (_) => daily == null
            ? const LoadingArea(height: 184)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.x14,
                children: [
                  if (today == null)
                    GameCard(
                      child: StatePanel(
                        icon: const GameIcon(GameIcons.clock),
                        message: words.dlyNone,
                      ),
                    )
                  else ...[
                    DailyToday(daily, shot: today),
                    if (daily.ends case final ends?)
                      Center(
                        child: TimeLeft(
                          ends,
                          builder: (context, left) =>
                              FeltTag(words.dlyNext(words.waitFor(left))),
                        ),
                      ),
                    const _Waiting(),
                  ],
                  _Streak(daily),
                  if (today != null) DailyStandings(today.day),
                  if (daily.last case final last?)
                    NavCard(
                      icon: GameIcons.eye,
                      title: words.dlyYesterday,
                      detail: switch (last.best) {
                        final best? => words.dailyResult(best),
                        null => words.dlyYesterdayNote,
                      },
                      onPressed: () => open(DailyGate.answer),
                    ),
                  _Reminder(isOn: daily.hasReminder),
                ],
              ),
      ),
    );
  }
}

/// A result that the server hasn't heard of, because there is no connection.
class _Waiting extends ConsumerWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWaiting =
        !ref.watch(isOnlineProvider) &&
        ref.watch(
          dailyNotesProvider.select((notes) => notes.finished.isNotEmpty),
        );
    return isWaiting
        ? FeltNote(AppLocalizations.of(context).dlyWaits)
        : const SizedBox.shrink();
  }
}

/// How many days in a row, and what a week of them pays.
class _Streak extends StatelessWidget {
  const _Streak(this.daily);

  final DailyShots daily;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final done = daily.daysOfWeek;
    final left = DailyShots.week - done;
    final coins = '${daily.weekCoins}';
    return DailyCard(
      title: words.dlyStreak(daily.streak),
      detail: switch ((left, daily.weekCoins)) {
        (_, 0) => words.dlyStreakPlain,
        (0, _) => words.dlyWeekDone(coins),
        _ => words.dlyStreakLeft(left, coins),
      },
      done: done,
      action: null,
    );
  }
}

/// One message a day at most, and the switch for it.
class _Reminder extends ConsumerWidget {
  const _Reminder({required this.isOn});

  final bool isOn;

  static const _what = 'daily shot reminder';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return GameCard(
      child: ChoiceField(
        label: words.dlyReminder,
        value: ref.watch(instantProvider.of(_what, isOn)),
        options: {true: words.on, false: words.off},
        note: words.dlyReminderNote,
        onChanged: (choice) => unawaited(
          ref
              .read(instantProvider.notifier)
              .change(
                _what,
                choice,
                () => ref.read(servicesProvider).dailyShot.remind(isOn: choice),
              ),
        ),
      ),
    );
  }
}
