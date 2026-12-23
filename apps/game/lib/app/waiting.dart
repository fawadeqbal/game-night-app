import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/kept_photo.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_domain/gn_domain.dart';

/// What waits for the player, for the badges on home and in the menu. Each
/// number is of things that are there to open or take on the screen it leads
/// to.
typedef Waiting = ({
  /// Gifts and prizes in the stash.
  int prizes,

  /// Finished activities whose reward can be taken.
  int missions,

  /// Today's reward: 1 until it is taken.
  int dailyReward,

  /// The day of the calendar: 1 until it is taken.
  int calendarDay,

  /// The free coins in the shop: 1 while they can be taken.
  int gift,
  int friendRequests,
  int gameInvites,
  int tournamentInvites,

  /// Unread in the inbox.
  int unread,

  /// Free rolls of the Lucky dice.
  int luckyRolls,
});

final waitingProvider = Provider<Waiting>((ref) {
  final counts =
      ref.watch(waitingCountsProvider).value ?? const WaitingCounts();
  final activities = ref.watch(_activitiesProvider).value;
  final people = ref.watch(peopleProvider).value ?? const [];
  final progress = ref.watch(progressProvider).value?.value;
  final calendar = ref.watch(calendarProvider).value;
  return (
    prizes: counts.stash,
    // The server counts every step of a milestone, and the screens show only
    // the next one.
    missions: activities == null
        ? counts.activities
        : ActivityKind.values.fold(
            0,
            (sum, kind) => sum + activities.readyIn(kind),
          ),
    dailyReward: progress != null && !progress.claimedToday ? 1 : 0,
    calendarDay: calendar?.isReady ?? false ? 1 : 0,
    gift: ref.watch(_isGiftReadyProvider) ? 1 : 0,
    friendRequests: people
        .where((person) => person.relation == Relation.received)
        .length,
    gameInvites: ref.watch(roomInvitesProvider).length,
    tournamentInvites: ref.watch(cupInvitesProvider).length,
    unread: unreadIn(ref.watch(unreadProvider).value),
    luckyRolls: progress?.luckyLeft ?? 0,
  );
});

extension WaitingByScreen on Waiting {
  /// What can be taken on [screen], as many as it shows.
  int on(AppScreen screen) => switch (screen) {
    AppScreen.activities => missions + dailyReward,
    // It shows the finished activities too.
    AppScreen.stash => prizes + missions,
    AppScreen.calendar => calendarDay,
    AppScreen.lucky => luckyRolls,
    AppScreen.store => gift,
    AppScreen.friends => friendRequests,
    AppScreen.rooms => gameInvites,
    AppScreen.tournaments => tournamentInvites,
    AppScreen.notifications => unread,
    _ => 0,
  };
}

/// Everything that waits in the menu, for the badge on its button. Only what
/// this player can open counts, and each thing once. The inbox has its own
/// number on the bell.
final waitingInMenuProvider = Provider<int>((ref) {
  final waiting = ref.watch(waitingProvider);
  final config = ref.watch(configProvider);
  final isGuest =
      ref.watch(accountProvider.select((account) => account?.isGuest)) ?? false;
  final total = [
    for (final screen in AppScreen.values)
      if (screen != AppScreen.notifications &&
          config.has(screen.feature ?? '') &&
          !(isGuest && screen.gate != null))
        waiting.on(screen),
  ].fold(0, (sum, count) => sum + count);
  // They are in the stash and among the activities.
  return total - waiting.missions;
});

/// Whether the shop's free coins can be taken. Turns true by itself when it is
/// time.
final _isGiftReadyProvider = Provider<bool>((ref) {
  final readyAt = ref.watch(
    _storeProvider.select((store) => store.value?.giftReadyAt),
  );
  if (readyAt == null) return false;
  final left = readyAt.difference(ref.watch(servicesProvider).clock.now());
  if (left <= Duration.zero) return true;
  final timer = Timer(left + const Duration(seconds: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return false;
});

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

/// Follows a copy on this phone, for whoever is signed in.
StreamProvider<T?> _copyProvider<T>(Kept<T> Function(Services services) of) =>
    StreamProvider<T?>((ref) {
      ref.watch(accountProvider.select((account) => account?.id));
      return watchKept(of(ref.watch(servicesProvider)))
          .map((copy) => copy?.value);
    });

/// How many lines of the inbox are unread, by what they are about.
final unreadProvider = StreamProvider<Map<NotificationCategory, int>>((ref) {
  ref.watch(accountProvider.select((account) => account?.id));
  return ref.watch(servicesProvider).notifications.watchUnread();
});

/// The numbers on the badges, as this phone knows them.
final waitingCountsProvider = _copyProvider((s) => s.notifications.waiting());

final _activitiesProvider = _copyProvider((s) => s.rewards.activities());
final _storeProvider = _copyProvider((s) => s.store.store());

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
  return photo == null ? null : keptPhoto(ref, photo);
});
