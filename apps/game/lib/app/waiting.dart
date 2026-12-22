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

  /// Today's reward, or a day of the calendar.
  bool isDailyReady,
});

final waitingProvider = Provider<Waiting>((ref) {
  final counts = ref.watch(_countsProvider).value ?? const WaitingCounts();
  final people = ref.watch(_peopleProvider).value ?? const [];
  final invites = [
    for (final invite in ref.watch(_invitesProvider).value ?? <GameInvite>[])
      if (!invite.dismissed) invite,
  ];
  final progress = ref.watch(progressProvider).value?.value;
  final calendar = ref.watch(_calendarProvider).value;
  final tournaments = invites.where((invite) => invite.isTournament).length;
  return (
    stash: counts.stash,
    activities: counts.activities,
    friendRequests: people
        .where((person) => person.relation == Relation.received)
        .length,
    gameInvites: invites.length - tournaments,
    tournamentInvites: tournaments,
    isDailyReady:
        (progress != null && !progress.claimedToday) ||
        (calendar != null &&
            !calendar.claimedToday &&
            calendar.claims < calendar.days.length),
  );
});

extension SomethingWaits on Waiting {
  bool get isAnything =>
      isDailyReady ||
      stash + activities + friendRequests + gameInvites + tournamentInvites > 0;
}

/// Follows a copy on this phone, for whoever is signed in.
StreamProvider<T?> _copyProvider<T>(Kept<T> Function(Services services) of) =>
    StreamProvider<T?>((ref) {
      ref.watch(accountProvider.select((account) => account?.id));
      return of(ref.watch(servicesProvider)).watch().map((copy) => copy?.value);
    });

final _countsProvider = _copyProvider((s) => s.notifications.waiting());
final _peopleProvider = _copyProvider((s) => s.friends.all());
final _invitesProvider = _copyProvider((s) => s.friends.invites());
final _calendarProvider = _copyProvider((s) => s.rewards.calendar());
final profileProvider = _copyProvider((s) => s.profile.mine());
