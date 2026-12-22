import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_domain/gn_domain.dart';

/// Where to go instead of [location], or null to stay.
///
/// Only the steps nobody can walk around are here: signing in and choosing a
/// name. A screen that is closed to guests or switched off says so itself, so
/// the player sees where they are and what to do.
String? redirectFor(
  String location, {
  required Account? account,
  required PendingLink pending,
}) {
  final screen = AppScreen.at(location);
  if (account == null) {
    if (screen == AppScreen.login || (screen?.signedOut ?? false)) return null;
    // Come back to it after signing in.
    if (screen != null && screen != AppScreen.home) pending.save(location);
    return AppScreen.login.path;
  }
  if (account.step == AccountStep.needsName) {
    if (screen != AppScreen.name && screen != AppScreen.login) {
      if (screen != null && screen != AppScreen.home) pending.save(location);
    }
    return screen == AppScreen.name ? null : AppScreen.name.path;
  }
  if (screen == AppScreen.login || screen == AppScreen.name) {
    return pending.take() ?? AppScreen.home.path;
  }
  // Nothing left to save.
  if (screen == AppScreen.save && !account.isGuest) return AppScreen.home.path;
  return screen == null ? AppScreen.home.path : null;
}

/// The screen a link asked for before the player had signed in.
final class PendingLink extends ValueNotifier<String?> {
  PendingLink() : super(null);

  void save(String location) => value = location;

  String? take() {
    final location = value;
    value = null;
    return location;
  }
}

final pendingLinkProvider = Provider<PendingLink>((ref) {
  final pending = PendingLink();
  ref.onDispose(pending.dispose);
  return pending;
});
