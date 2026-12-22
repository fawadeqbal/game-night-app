import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_domain/gn_domain.dart';

/// What waits for the player, for the badges and the dots on home and in the
/// menu.
typedef Waiting = ({
  int stash,
  int activities,
  int friendRequests,
  int gameInvites,
  int tournamentInvites,

  /// Unread in the inbox.
  int unread,

  /// Free rolls of the Lucky dice.
  int luckyRolls,

  /// Today's reward.
  bool isRewardReady,

  /// A day of the calendar.
  bool isCalendarReady,

  /// The shop's deals change every day, and today's weren't seen yet.
  bool isShopNew,
});

final waitingProvider = Provider<Waiting>((ref) {
  final counts =
      ref.watch(waitingCountsProvider).value ?? const WaitingCounts();
  final people = ref.watch(peopleProvider).value ?? const [];
  final progress = ref.watch(progressProvider).value?.value;
  final calendar = ref.watch(calendarProvider).value;
  return (
    stash: counts.stash,
    activities: counts.activities,
    friendRequests: people
        .where((person) => person.relation == Relation.received)
        .length,
    gameInvites: ref.watch(roomInvitesProvider).length,
    tournamentInvites: ref.watch(cupInvitesProvider).length,
    unread: unreadIn(ref.watch(unreadProvider).value),
    luckyRolls: progress?.luckyLeft ?? 0,
    isRewardReady: progress != null && !progress.claimedToday,
    isCalendarReady: calendar?.isReady ?? false,
    isShopNew:
        progress != null &&
        ref.watch(settingsProvider.select((all) => all[shopSeenSetting])) !=
            dayOf(progress),
  );
});

/// The last day the player saw the shop, kept on this phone.
const shopSeenSetting = 'shop_seen';

/// The server's day, as [shopSeenSetting] keeps it.
String dayOf(Progress progress) =>
    progress.today.toIso8601String().split('T').first;

final cupInvitesProvider = _invitesTo(tournaments: true);
final roomInvitesProvider = _invitesTo(tournaments: false);

Provider<List<GameInvite>> _invitesTo({required bool tournaments}) => Provider(
  (ref) => [
    for (final invite in ref.watch(invitesProvider))
      if (invite.isTournament == tournaments) invite,
  ],
);

int unreadIn(Map<NotificationCategory, int>? unread) =>
    unread?.values.fold<int>(0, (sum, count) => sum + count) ?? 0;

extension SomethingWaits on Waiting {
  bool get isDailyReady => isRewardReady || isCalendarReady;

  /// The inbox has its own number, so it doesn't count here.
  bool get isAnything =>
      isDailyReady ||
      isShopNew ||
      stash +
              activities +
              friendRequests +
              gameInvites +
              tournamentInvites +
              luckyRolls >
          0;
}

/// Follows a copy on this phone, for whoever is signed in.
StreamProvider<T?> _copyProvider<T>(Kept<T> Function(Services services) of) =>
    StreamProvider<T?>((ref) {
      ref.watch(accountProvider.select((account) => account?.id));
      return of(ref.watch(servicesProvider)).watch().map((copy) => copy?.value);
    });

/// How many lines of the inbox are unread, by what they are about.
final unreadProvider = StreamProvider<Map<NotificationCategory, int>>((ref) {
  ref.watch(accountProvider.select((account) => account?.id));
  return ref.watch(servicesProvider).notifications.watchUnread();
});

/// The numbers on the badges, as this phone knows them.
final waitingCountsProvider = _copyProvider((s) => s.notifications.waiting());

/// Friends and requests, as this phone knows them.
final peopleProvider = _copyProvider((s) => s.friends.all());

/// Who this player blocked. Null until the phone knows, which is never with a
/// server that has no blocking yet.
final blockedProvider = _copyProvider((s) => s.friends.blocked());

/// What someone is to this player, as this phone knows it. Null until it does.
final relationProvider = Provider.autoDispose.family<Relation?, String>((
  ref,
  userId,
) {
  if (ref.watch(accountProvider)?.id == userId) return Relation.me;
  final people = ref.watch(peopleProvider).value;
  if (people == null) return null;
  return people
          .where((person) => person.userId == userId)
          .firstOrNull
          ?.relation ??
      Relation.none;
});
final _invitesProvider = _copyProvider((s) => s.friends.invites());

/// Invites that wait for an answer. A room is over long before a tournament.
final invitesProvider = Provider<List<GameInvite>>((ref) {
  final now = ref.watch(servicesProvider).clock.now();
  return [
    for (final invite in ref.watch(_invitesProvider).value ?? <GameInvite>[])
      if (invite.isTournament || now.difference(invite.at).inDays < 2) invite,
  ];
});

/// This month's rewards, as this phone knows them.
final calendarProvider = _copyProvider((s) => s.rewards.calendar());
final profileProvider = _copyProvider((s) => s.profile.mine());

/// The player's own photo, or null.
final myPhotoProvider = Provider<ImageProvider?>((ref) {
  final photo = ref.watch(profileProvider).value?.photo;
  if (photo == null) return null;
  final address = ref.watch(servicesProvider).profile.photoUrl(photo);
  return NetworkImage('$address');
});
