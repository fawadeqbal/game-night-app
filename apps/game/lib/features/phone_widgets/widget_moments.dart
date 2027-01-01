import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/features/phone_widgets/cup_moments.dart';
import 'package:game_night/features/phone_widgets/daily_moments.dart';
import 'package:game_night/features/phone_widgets/friends_moments.dart';
import 'package:game_night/features/phone_widgets/rank_moments.dart';
import 'package:game_night/features/phone_widgets/widget_moment.dart';
import 'package:game_night/features/phone_widgets/widget_source.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What a widget of [kind] shows from [now] on, and when that changes by
/// itself. Empty while the phone doesn't know enough: it keeps what it has.
List<WidgetMoment> widgetMoments(
  HomeWidgetKind kind,
  WidgetSource source,
  AppLocalizations words,
  DateTime now,
) {
  if (kind == HomeWidgetKind.play) return _play(source, words, now);
  final account = source.account;
  if (account == null) {
    return [
      WidgetMoment.news(
        title: words.appTitle,
        detail: words.widgetSignInNote,
        action: words.widgetSignIn,
        location: AppScreen.login.path,
        facts: const WidgetFacts(title: ''),
      ),
    ];
  }
  if (_gate(kind) case (final screen, final title) when account.isGuest) {
    return [
      WidgetMoment.news(
        title: title(words),
        detail: words.widgetGuestNote,
        action: words.save,
        location: screen.path,
        facts: const WidgetFacts(title: ''),
      ),
    ];
  }
  return switch (kind) {
    HomeWidgetKind.play => _play(source, words, now),
    HomeWidgetKind.daily => dailyMoments(source, words, now),
    HomeWidgetKind.goals => goalsMoments(source, words, now),
    HomeWidgetKind.all => allMoments(source, words, now),
    HomeWidgetKind.rank => rankMoments(source, words, now),
    HomeWidgetKind.cup => cupMoments(source, words, now),
    HomeWidgetKind.friends => friendsMoments(source, words, now),
  };
}

/// Those that guests save their progress for first.
(AppScreen, String Function(AppLocalizations))? _gate(HomeWidgetKind kind) =>
    switch (kind) {
      HomeWidgetKind.rank => (AppScreen.ranked, (words) => words.titleRanked),
      HomeWidgetKind.cup => (
        AppScreen.tournaments,
        (words) => words.titleTournaments,
      ),
      HomeWidgetKind.friends => (
        AppScreen.friends,
        (words) => words.titleFriends,
      ),
      _ => null,
    };

/// A room is likely over after this.
const _roomLasts = Duration(hours: 2);

/// As many as there is room for, the oldest ones.
const _gamesInWidget = 6;

List<WidgetMoment> _play(
  WidgetSource source,
  AppLocalizations words,
  DateTime now,
) {
  final room = source.ongoing.whereType<OngoingRoom>().firstOrNull;
  // Not a search, which ends when they leave.
  final isWaiting =
      room != null &&
      (room.status == RoomStatus.playing || room.kind == RoomKind.casual);
  WidgetMoment games([DateTime? from]) => WidgetMoment(
    (size, {required isRounded}) => size == PhoneWidgetSize.small
        ? PlayPhoneWidget.small(
            play: words.play,
            location: AppScreen.play.path,
            isRounded: isRounded,
          )
        : PlayPhoneWidget.wide(
            title: words.widgetPickGame,
            play: words.titleQuick,
            location: AppScreen.quick.path,
            games: [
              for (final game in GameKind.values.take(_gamesInWidget))
                (
                  look: game.look,
                  name: words.gameShort(game),
                  location: AppScreen.newRoom.location(game.id),
                ),
            ],
            isRounded: isRounded,
          ),
    says: words.widgetPickGame,
    location: AppScreen.play.path,
    from: from,
  );
  return [
    if (isWaiting)
      WidgetMoment.news(
        title: room.name,
        detail: words.widgetWaiting,
        action: words.carryOn,
        location: AppScreen.room.location(room.code),
        look: GameLook.doubleSix,
      ),
    games(isWaiting ? nextHour(now).add(_roomLasts) : null),
  ];
}

/// Times that follow from when the player looked are whole hours, or every
/// look would be a change.
DateTime nextHour(DateTime now) =>
    DateTime(now.year, now.month, now.day, now.hour + 1);
