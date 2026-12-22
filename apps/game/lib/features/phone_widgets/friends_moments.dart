import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/friends/pending_invites.dart';
import 'package:game_night/features/phone_widgets/widget_moment.dart';
import 'package:game_night/features/phone_widgets/widget_source.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A game that was on is likely over after this. In steps, or every look
/// would be a change.
const _gameLasts = Duration(minutes: 20);

/// Invites first, then games to watch. Without any, a way to start one.
List<WidgetMoment> friendsMoments(
  WidgetSource source,
  AppLocalizations words,
  DateTime now,
) {
  final people = source.people;
  if (people == null) return const [];
  final friends = [
    for (final person in people)
      if (person.relation == Relation.friend) _face(person.userId, person.name),
  ];
  final invites = [
    for (final invite in source.invites)
      if (!invite.dismissed)
        (
          friend: _face(invite.fromId, invite.fromName),
          title: words.invitedYou(invite.fromName),
          detail: invite.title,
          action: words.join,
          location: invite.place,
          isGame: false,
        ),
  ];
  final games = [
    for (final game in source.live ?? const <LiveGame>[])
      if (game.players
              .where((p) => game.friendIds.contains(p.userId))
              .firstOrNull
          case final friend?)
        (
          friend: _face(friend.userId, friend.name),
          title: words.widgetIsPlaying(friend.name),
          detail: words.gameName(game.game),
          action: words.watch,
          location: AppScreen.room.location(game.code),
          isGame: true,
        ),
  ];
  final steps = now.millisecondsSinceEpoch ~/ _gameLasts.inMilliseconds + 2;
  final over = DateTime.fromMillisecondsSinceEpoch(
    steps * _gameLasts.inMilliseconds,
  );
  return WidgetMoment.changes([
    _friends([...invites, ...games], friends, words, null),
    if (games.isNotEmpty) _friends(invites, friends, words, over),
  ]);
}

WidgetFriend _face(String id, String name) =>
    (name: name, color: PlayerAvatar.colorOf(id));

WidgetMoment _friends(
  List<WidgetFriendNews> news,
  List<WidgetFriend> friends,
  AppLocalizations words,
  DateTime? from,
) => WidgetMoment(
  (size, {required isRounded}) => FriendsPhoneWidget(
    title: words.titleFriends,
    news: news,
    friends: friends,
    quiet: words.widgetNobody,
    quietNote: words.widgetNobodyNote,
    action: words.createRoom,
    isRounded: isRounded,
  ),
  says: [
    words.titleFriends,
    for (final one in news.take(2)) '${one.title}, ${one.detail}',
    if (news.isEmpty) words.widgetNobody,
  ].join('. '),
  looks: [
    for (final one in news.take(2)) one.location,
    if (news.isEmpty)
      for (final friend in friends.take(3)) '${friend.name}${friend.color}',
  ].join(' '),
  location: news.isEmpty ? AppScreen.newRoom.path : AppScreen.friends.path,
  from: from,
);
