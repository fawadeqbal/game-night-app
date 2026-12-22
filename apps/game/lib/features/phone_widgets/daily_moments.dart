import 'dart:math';

import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/phone_widgets/widget_moment.dart';
import 'package:game_night/features/phone_widgets/widget_source.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

final String _place = AppScreen.activities.location('daily');

const _week = 7;

/// After these a streak is over whatever they own, so nothing changes.
const _days = Progress.mostFreezes + 2;

List<WidgetMoment> _byDay(
  WidgetSource source,
  DateTime now,
  WidgetMoment Function(Progress progress, DateTime? from) at,
) {
  final progress = source.progress?.at(now);
  if (progress == null) return const [];
  return WidgetMoment.changes([
    at(progress, null),
    for (var day = 1; day <= _days; day++)
      at(progress.inDays(day), progress.inDays(day - 1).dayEnds),
  ]);
}

/// The streak, today's reward, and what comes after midnight.
List<WidgetMoment> dailyMoments(
  WidgetSource source,
  AppLocalizations words,
  DateTime now,
) => _byDay(source, now, (progress, from) {
  final daily = dailyWords(progress, source.prices, words);
  return WidgetMoment(
    (size, {required isRounded}) =>
        DailyPhoneWidget(daily, size: size, isRounded: isRounded),
    says: _say(daily),
    looks: '${daily.done}',
    location: _place,
    from: from,
    facts: WidgetFacts(
      title: '${daily.streak}',
      detail: daily.streakLabel,
      share: daily.done / _week,
    ),
  );
});

/// Today's challenges. Tomorrow's are only known to be new.
List<WidgetMoment> goalsMoments(
  WidgetSource source,
  AppLocalizations words,
  DateTime now,
) => _byDay(source, now, (progress, from) {
  final goals = goalsWords(progress, words);
  return WidgetMoment(
    (size, {required isRounded}) =>
        GoalsPhoneWidget(goals, isRounded: isRounded),
    says: _sayGoals(goals),
    location: _place,
    from: from,
  );
});

/// Who they are, the streak, the challenges and Play.
List<WidgetMoment> allMoments(
  WidgetSource source,
  AppLocalizations words,
  DateTime now,
) => _byDay(source, now, (progress, from) {
  final account = source.account!;
  final daily = dailyWords(progress, source.prices, words);
  final goals = goalsWords(progress, words);
  final level = words.levelNumber('${progress.level}');
  final coins = formatShort(progress.balance.coins);
  return WidgetMoment(
    (size, {required isRounded}) => AllPhoneWidget(
      name: account.name,
      color: PlayerAvatar.colorOf(account.id),
      level: level,
      coins: coins,
      daily: daily,
      goals: goals,
      play: words.play,
      dailyLocation: _place,
      playLocation: AppScreen.play.path,
      isRounded: isRounded,
    ),
    says: [
      account.name,
      level,
      words.dailyCoins(coins),
      _say(daily),
      _sayGoals(goals),
    ].join('. '),
    looks: account.id,
    location: AppScreen.home.path,
    from: from,
  );
});

DailyWidgetWords dailyWords(
  Progress progress,
  PriceList? prices,
  AppLocalizations words,
) {
  final done = progress.rewardDaysDone;
  final isClaimed = progress.claimedToday;
  // Before the prices are known there is only the day to tell.
  final next = isClaimed ? done % _week + 1 : progress.rewardDay;
  final coins = prices?.dailyCoins.elementAtOrNull(next - 1);
  final isFrozen = !isClaimed && progress.freezesNeeded > 0;
  final hasCoins = !isClaimed && !isFrozen && coins != null;
  return DailyWidgetWords(
    streak: progress.streak,
    streakLabel: words.widgetDayStreak(progress.streak),
    title: progress.streak == 0
        ? words.widgetNewStreak
        : words.widgetStreak(progress.streak),
    detail: isFrozen
        ? words.widgetFreeze(progress.freezesNeeded)
        : hasCoins
        ? words.widgetCoinsToday('$coins')
        : !isClaimed
        ? words.widgetDay('$next')
        : coins == null
        ? words.dailyTomorrow
        : words.widgetComeBack('$coins'),
    hasCoins: hasCoins,
    isFrozen: isFrozen,
    done: done,
    days: [
      for (var day = 1; day <= _week; day++)
        !isClaimed && day == next ? words.today : words.widgetDay('$day'),
    ],
    claim: isClaimed ? null : words.widgetClaimDay('$next'),
    claimShort: isClaimed ? null : words.storeClaim,
  );
}

GoalsWidgetWords goalsWords(Progress progress, AppLocalizations words) {
  final known = [
    for (final challenge in progress.challenges)
      if (words.challengeName(challenge.id) case final name?)
        (challenge: challenge, name: name),
  ];
  final done = known.where((one) => one.challenge.done).length;
  return GoalsWidgetWords(
    title: words.chalTitle,
    count: words.widgetOf('$done', '${known.length}'),
    note: words.widgetNewGoals,
    goals: [
      for (final (:challenge, :name) in known)
        (
          name: name,
          state: challenge.done
              ? words.done
              : words.widgetOf(
                  '${min(challenge.progress, challenge.goal)}',
                  '${challenge.goal}',
                ),
          share: challenge.done
              ? 1
              : (challenge.progress / max(challenge.goal, 1)).clamp(0, .99),
        ),
    ],
  );
}

String _say(DailyWidgetWords daily) =>
    [daily.title, daily.detail, ?daily.claim].join('. ');

String _sayGoals(GoalsWidgetWords goals) => goals.goals.isEmpty
    ? goals.note
    : [
        goals.title,
        for (final goal in goals.goals) '${goal.name}: ${goal.state}',
      ].join('. ');
