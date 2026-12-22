import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What the player can do about someone. Everything shows at once, and waits
/// for a connection when there is none.
final class FriendActions {
  FriendActions(BuildContext context, WidgetRef ref)
    : _words = AppLocalizations.of(context),
      _toasts = ref.read(toastsProvider.notifier),
      _friends = ref.read(servicesProvider).friends;

  final AppLocalizations _words;
  final Toasts _toasts;
  final FriendsRepository _friends;

  /// Asks [person] to be friends, or says yes when [hasAsked].
  Future<void> add(Person person, {required bool hasAsked}) async {
    await _friends.request(person.userId, name: person.name);
    _toasts.show(
      hasAsked
          ? _words.friendsNow(person.name)
          : _words.friendAsked(person.name),
      ToastKind.ok,
    );
  }

  Future<void> decline(String friendshipId) async {
    await _friends.respond(friendshipId, accept: false);
    _toasts.show(_words.friendDeclined);
  }

  Future<void> takeBack(Person person) async {
    await _friends.remove(person.userId);
    _toasts.show(_words.friendTakenBack);
  }

  Future<void> remove(Person person) async {
    await _friends.remove(person.userId);
    _toasts.show(_words.friendRemoved);
  }
}
