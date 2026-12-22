import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/features/phone_widgets/widget_moment.dart';
import 'package:game_night/features/phone_widgets/widget_source.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

/// So many days it counts down by itself. Then it says when the season ends.
const _counted = 4;

/// The tier, and the days left in the season.
List<WidgetMoment> rankMoments(
  WidgetSource source,
  AppLocalizations words,
  DateTime now,
) {
  final ranked = source.ranked;
  if (ranked == null) return const [];
  final end = SeasonMonth.parse(ranked.season).end;
  WidgetMoment over([DateTime? from]) => WidgetMoment.news(
    title: words.titleRanked,
    detail: words.widgetNewSeason,
    action: words.playRanked,
    location: AppScreen.ranked.path,
    from: from,
    facts: const WidgetFacts(title: ''),
  );
  if (!now.isBefore(end)) return [over()];

  final tier = words.tierName(ranked.tier);
  final share = ranked.tier.progress(ranked.points);
  final next = switch (ranked.tier.next) {
    final next? => words.pointsToTier(
      '${next.from - ranked.points}',
      words.tierName(next),
    ),
    null => '',
  };
  WidgetMoment standing(String left, DateTime? from) => WidgetMoment(
    (size, {required isRounded}) => RankPhoneWidget(
      look: ranked.tier.look,
      tier: tier,
      left: left,
      standing: words.standingOf(ranked),
      next: next,
      share: share,
      play: words.playRanked,
      size: size,
      isRounded: isRounded,
    ),
    says: [tier, words.standingOf(ranked), next, left].join('. '),
    location: AppScreen.ranked.path,
    from: from,
    facts: WidgetFacts(title: '${ranked.points}', detail: tier, share: share),
  );

  // As the season's own screen counts them: whole days, so fewer at midnight.
  final days = end.difference(now).inDays;
  final last = DateFormat.MMMd(words.localeName)
      .format(end.subtract(const Duration(minutes: 1)).toLocal());
  return [
    standing(words.widgetDaysLeft(days), null),
    for (var day = 1; day <= _counted && day <= days; day++)
      standing(
        day == _counted
            ? words.widgetEnds(last)
            : words.widgetDaysLeft(days - day),
        end.subtract(Duration(days: days - day + 1)),
      ),
    over(end),
  ];
}
