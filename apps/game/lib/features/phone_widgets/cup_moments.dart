import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/features/phone_widgets/widget_moment.dart';
import 'package:game_night/features/phone_widgets/widget_moments.dart';
import 'package:game_night/features/phone_widgets/widget_source.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

typedef _Cup = ({
  String name,
  GameKind game,
  DateTime at,
  String? code,
  String? champion,
  bool isWeekly,
});

/// How long a cup is taken to be on, and a match to wait.
const _lasts = Duration(hours: 3);

/// The next cup and the way to it: a day, then a clock, then the game.
List<WidgetMoment> cupMoments(
  WidgetSource source,
  AppLocalizations words,
  DateTime now,
) {
  final weekly = source.weekly;
  final cups = source.cups;
  // Someone without any weekly cup may have a server that doesn't know them.
  if (cups == null) return const [];
  final next =
      <_Cup>[
        for (final cup in weekly ?? const <WeeklyCup>[])
          if (cup.isOn)
            (
              name: cup.name,
              game: cup.game,
              at: cup.nextAt,
              code: cup.code,
              champion: cup.champions.firstOrNull?.name,
              isWeekly: true,
            ),
        for (final cup in cups)
          if ((cup.status, cup.startsAt) case (
            TournamentStatus.registration,
            final at?,
          ))
            if (weekly?.every((known) => known.tournamentId != cup.id) ?? true)
              (
                name: cup.name,
                game: cup.game,
                at: at,
                code: cup.code,
                champion: null,
                isWeekly: false,
              ),
      ].where((cup) => cup.at.add(_lasts).isAfter(now)).toList()..sort(
        (a, b) => a.at.compareTo(b.at),
      );

  final match = source.ongoing.whereType<OngoingMatch>().firstOrNull;
  final free = match == null ? now : nextHour(now).add(_lasts);
  return [
    if (match != null) _match(match, words),
    ..._until(next.firstOrNull, words, free, match == null ? null : free),
  ];
}

WidgetMoment _match(OngoingMatch match, AppLocalizations words) {
  final name = match.stage.tournament;
  final stage = words.stageTitle(match.stage);
  return WidgetMoment(
    (size, {required isRounded}) => CupPhoneWidget(
      name: name,
      lead: '',
      big: words.widgetMatchReady,
      when: stage,
      detail: stage,
      action: words.widgetOpenMatch,
      size: size,
      isRounded: isRounded,
    ),
    says: [name, words.widgetMatchReady, stage].join('. '),
    location: AppScreen.tournament.location(match.tournamentCode),
    facts: WidgetFacts(title: name, detail: words.widgetMatchReady),
  );
}

/// What [cup] shows from [now] on. The first of them starts at [from].
List<WidgetMoment> _until(
  _Cup? cup,
  AppLocalizations words,
  DateTime now,
  DateTime? from,
) {
  WidgetMoment none(DateTime? from) => WidgetMoment.news(
    title: words.titleTournaments,
    detail: words.widgetNoCup,
    action: words.open,
    location: AppScreen.tournaments.path,
    from: from,
    facts: const WidgetFacts(title: ''),
  );
  if (cup == null) return [none(from)];

  final over = cup.at.add(_lasts);
  final day = cup.at.toLocal();
  final morning = DateTime(day.year, day.month, day.day);
  DateTime? since(DateTime time) => time.isAfter(now) ? time : from;
  return [
    if (now.isBefore(morning)) _later(cup, words, from),
    if (now.isBefore(cup.at)) _counting(cup, words, since(morning)),
    if (now.isBefore(over)) _on(cup, words, since(cup.at)),
    if (cup.isWeekly)
      _later(
        (
          name: cup.name,
          game: cup.game,
          at: DateTime(day.year, day.month, day.day + 7, day.hour, day.minute),
          code: null,
          champion: null,
          isWeekly: true,
        ),
        words,
        since(over),
      )
    else
      none(since(over)),
  ];
}

WidgetMoment _cup(
  _Cup cup,
  AppLocalizations words, {
  required String lead,
  required String big,
  required String when,
  required DateTime? from,
  required WidgetFacts facts,
  DateTime? until,
  String? action,
}) {
  final detail = '${words.gameName(cup.game)} · $when';
  final champion = switch (cup.champion) {
    final name? => words.widgetLastChampion(name),
    null => '',
  };
  return WidgetMoment(
    (size, {required isRounded}) => CupPhoneWidget(
      name: cup.name,
      lead: lead,
      big: big,
      until: until,
      when: when,
      detail: detail,
      champion: champion,
      action: size == PhoneWidgetSize.small ? null : action,
      size: size,
      isRounded: isRounded,
    ),
    says: [
      cup.name,
      if (big.isEmpty) lead else big,
      detail,
      champion,
    ].where((part) => part.isNotEmpty).join('. '),
    looks: '${until?.millisecondsSinceEpoch}',
    location: switch (cup.code) {
      final code? => AppScreen.tournament.location(code),
      null => AppScreen.tournaments.path,
    },
    from: from,
    facts: facts,
  );
}

WidgetMoment _later(_Cup cup, AppLocalizations words, DateTime? from) {
  final when = words.dayAndTime(cup.at);
  return _cup(
    cup,
    words,
    lead: words.widgetNextCup,
    big: words.weekdayOf(cup.at),
    when: when,
    action: cup.code == null ? words.open : words.widgetJoinCup,
    from: from,
    facts: WidgetFacts(title: cup.name, detail: when),
  );
}

WidgetMoment _counting(_Cup cup, AppLocalizations words, DateTime? from) =>
    _cup(
      cup,
      words,
      lead: words.widgetStartsIn,
      big: '',
      until: cup.at,
      when: '${words.today}, ${words.timeOfDay(cup.at)}',
      action: cup.code == null ? words.open : words.widgetJoinCup,
      from: from,
      facts: WidgetFacts(
        title: cup.name,
        detail: words.widgetStartsIn,
        until: cup.at,
      ),
    );

WidgetMoment _on(_Cup cup, AppLocalizations words, DateTime? from) => _cup(
  cup,
  words,
  lead: '',
  big: words.playingNow,
  when: words.timeOfDay(cup.at),
  action: words.open,
  from: from,
  facts: WidgetFacts(title: cup.name, detail: words.playingNow),
);
