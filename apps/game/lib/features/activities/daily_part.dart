import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/collect_button.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/activities/challenges_card.dart';
import 'package:game_night/features/locker/locker_copies.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What is new every day: the reward, the calendar, Lucky dice and three
/// challenges.
class DailyPart extends ConsumerWidget {
  const DailyPart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider).value?.value;
    if (progress == null) return const LoadingArea(height: 184);
    final config = ref.watch(configProvider);
    final calendar = ref.watch(calendarProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x12,
      children: [
        _Reward(progress),
        if (calendar != null && config.has(AppScreen.calendar.feature!))
          _CalendarCard(calendar),
        if (config.has(AppScreen.lucky.feature!)) _Lucky(progress.luckyLeft),
        ChallengesCard(progress),
      ],
    );
  }
}

class _Reward extends ConsumerWidget {
  const _Reward(this.progress);

  final Progress progress;

  static const _last = 7;

  String _detail(AppLocalizations words, PriceList? prices) {
    if (progress.claimedToday) return words.dailyTomorrow;
    final day = progress.rewardDay;
    final coins = prices?.dailyCoins.elementAtOrNull(day - 1);
    if (coins == null) return '';
    return day == _last
        ? words.dailySeven('$coins', '${prices!.daySevenGems}')
        : words.dailyCoins('$coins');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final day = '${progress.rewardDay}';
    final title = progress.claimedToday
        ? words.dailyStreak(progress.streak)
        : words.dailyTitle(day);
    return DailyCard(
      title: title,
      detail: _detail(words, ref.watch(pricesProvider).value),
      done: progress.rewardDaysDone,
      note: !progress.claimedToday && progress.freezesNeeded > 0
          ? words.dailyFreeze(progress.freezesNeeded)
          : null,
      action: progress.claimedToday
          ? null
          : CollectButton(
              title: title,
              done: progress.freezesNeeded > 0
                  ? words.dailySaved(day)
                  : words.dailyGot(day),
              onCollect: () async {
                final claimed = await ref
                    .read(servicesProvider)
                    .progress
                    .claimDaily();
                return claimed.map((reward) => Reward(money: reward.money));
              },
            ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard(this.calendar);

  final RewardCalendar calendar;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final month = words.seasonMonthName(SeasonMonth.parse(calendar.month));
    final isReady = calendar.isReady;
    return PlayCard(
      kind: PlayCardKind.calendar,
      emoji: '📅',
      title: words.calTitle(month),
      detail: switch ((calendar.next, calendar.nextRare)) {
        (null, _) => words.calAllDone,
        (final next?, _) when isReady =>
          next.rare
              ? words.calDayRare('${next.day}')
              : words.calDayReady('${next.day}'),
        (_, final rare?) => words.calNextRare('${rare.day}'),
        _ => words.calTomorrow,
      },
      action: isReady
          ? words.storeClaim
          : '${calendar.claims}/${calendar.days.length}',
      isReady: isReady,
      onPressed: () => AppNavigation.of(context).open(AppScreen.calendar.path),
    );
  }
}

class _Lucky extends StatelessWidget {
  const _Lucky(this.left);

  /// Free plays today.
  final int left;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return PlayCard(
      kind: PlayCardKind.lucky,
      emoji: '🎲',
      title: words.titleLucky,
      detail: words.luckyPlaysLeft(left),
      action: left > 0 ? words.luckyPlay : words.luckyOpen,
      isReady: left > 0,
      onPressed: () => AppNavigation.of(context).open(AppScreen.lucky.path),
    );
  }
}
