import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/home/ongoing_cards.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/here.dart';
import 'package:gn_domain/gn_domain.dart';

/// Something that calls the player to a game, from the top of any screen.
@immutable
sealed class Call {
  const Call();
}

/// A friend asks them to play.
final class InviteCall extends Call {
  const InviteCall(this.invite);

  final GameInvite invite;

  // The same invite can come again later.
  @override
  bool operator ==(Object other) =>
      other is InviteCall &&
      other.invite.id == invite.id &&
      other.invite.at == invite.at;

  @override
  int get hashCode => Object.hash(invite.id, invite.at);
}

/// A game they are still in goes on without them.
final class GameCall extends Call {
  const GameCall(this.room);

  final OngoingRoom room;

  @override
  bool operator ==(Object other) =>
      other is GameCall && other.room.id == room.id;

  @override
  int get hashCode => room.id.hashCode;
}

/// The calls on show. Each comes once, two at a time at most. They wait while
/// the player is in a game, and an invite stays in its list after it went.
final callsProvider = NotifierProvider<Calls, List<Call>>(Calls.new);

final class Calls extends Notifier<List<Call>> {
  static const _most = 2;

  /// Before the same game calls again.
  static const _pause = Duration(minutes: 2);

  /// Where nothing may cover the screen.
  static const _quiet = {
    null,
    AppScreen.login,
    AppScreen.save,
    AppScreen.name,
    AppScreen.room,
    AppScreen.watch,
    AppScreen.quick,
    AppScreen.ranked,
    AppScreen.cpu,
    AppScreen.offline,
    AppScreen.nearby,
    AppScreen.replay,
  };

  final _seen = <InviteCall>{};
  final _called = <String, DateTime>{};

  @override
  List<Call> build() {
    // Another player has other calls.
    final id = ref.watch(accountProvider.select((account) => account?.id));
    _seen.clear();
    _called.clear();
    if (id == null) return const [];
    ref
      ..listen(invitesProvider, (_, _) => state = _next(state))
      ..listen(hereProvider, (_, _) => state = _next(state))
      ..listen(ongoingProvider, (_, going) {
        if (!going.isLoading) state = _next(state, going: going.value);
      });
    return _next(const []);
  }

  /// Puts one away.
  void close(Call call) =>
      state = _next([...state.where((shown) => shown != call)]);

  /// What to show after [shown].
  List<Call> _next(List<Call> shown, {List<Ongoing>? going}) {
    final here = ref.read(hereProvider);
    final screen = AppScreen.at(here);
    if (_quiet.contains(screen)) {
      _forget(here);
      return const [];
    }
    final invites = [for (final i in ref.read(invitesProvider)) InviteCall(i)];
    final next = <Call>[
      for (final call in shown)
        if (call is GameCall || invites.contains(call)) call,
    ];
    final game = going?.whereType<OngoingRoom>().where(_isOn).firstOrNull;
    // Home has a card for it.
    if (game != null && screen != AppScreen.home && _mayCall(game)) {
      next.insert(0, GameCall(game));
    }
    for (final call in invites) {
      if (next.length >= _most) break;
      if (call.invite.dismissed || !_seen.add(call)) continue;
      next.add(call);
      _putAside(call);
    }
    if (next.length > shown.length) ref.read(buzzProvider)(BuzzKind.medium);
    return next;
  }

  bool _isOn(OngoingRoom room) => room.status == RoomStatus.playing;

  bool _mayCall(OngoingRoom room) {
    final now = ref.read(servicesProvider).clock.now();
    final last = _called[room.id];
    if (last != null && now.difference(last) < _pause) return false;
    _called[room.id] = now;
    return true;
  }

  /// An invite to the room the player is in was answered by coming.
  void _forget(String here) {
    for (final invite in ref.read(invitesProvider)) {
      final call = InviteCall(invite);
      if (invite.dismissed || !here.endsWith('/${invite.code}')) continue;
      if (_seen.add(call)) _putAside(call);
    }
  }

  /// On every phone of the player.
  void _putAside(InviteCall call) => Future.microtask(
    () => ref.read(servicesProvider).friends.dismissInvite(call.invite.id),
  );
}
