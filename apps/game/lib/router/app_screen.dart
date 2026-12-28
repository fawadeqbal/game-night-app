import 'package:gn_domain/gn_domain.dart';

/// What a guest has to save their progress for.
enum GuestGate { quickMatch, ranked, season, tournaments, clubs, friends }

/// Every screen with an address. The addresses are the web app's without the
/// `#`, so a link opens the same thing in both apps.
enum AppScreen {
  home('/'),

  // Account.
  login('/login'),
  save('/save'),
  name('/name'),
  settings('/settings'),
  fair('/fair'),
  notifications('/notifications', tabs: true),
  support('/support', argument: true),
  rules('/rules', signedOut: true),

  // Play.
  play('/play'),
  newRoom('/new', argument: true, online: true),
  join('/join', argument: true, online: true),
  room('/room', argument: true),
  rooms('/rooms'),
  openRooms('/open', tabs: true, feature: 'open_rooms', online: true),
  watch('/watch', argument: true, online: true),
  quick(
    '/quick',
    argument: true,
    gate: GuestGate.quickMatch,
    feature: 'quick',
    online: true,
  ),
  ranked('/ranked', gate: GuestGate.ranked, feature: 'ranked', online: true),
  cpu('/cpu', argument: true),
  training('/training', argument: true),

  /// Open to someone who comes from a friend's link and has no account yet.
  dailyShot(
    '/shot',
    argument: true,
    signedOut: true,
    feature: 'daily_shot',
  ),
  offline('/offline', argument: true, signedOut: true),

  /// Only in the app: a browser can't reach the phones around it.
  nearby('/nearby', argument: true),

  // After a game.
  history('/history'),
  game('/game', argument: true),
  replay('/replay', argument: true),
  clip('/clip', argument: true),

  // Competing.
  tournaments(
    '/tournaments',
    gate: GuestGate.tournaments,
    feature: 'tournaments',
  ),
  newTournament(
    '/tnew',
    argument: true,
    online: true,
    gate: GuestGate.tournaments,
    feature: 'tournaments',
  ),
  tournament(
    '/t',
    argument: true,
    gate: GuestGate.tournaments,
    feature: 'tournaments',
  ),
  season('/season', tabs: true, gate: GuestGate.season),
  leaderboard('/leaderboard'),
  clubs('/clubs', gate: GuestGate.clubs, feature: 'clubs'),
  club('/club', argument: true, gate: GuestGate.clubs, feature: 'clubs'),
  joinClub(
    '/cj',
    argument: true,
    online: true,
    gate: GuestGate.clubs,
    feature: 'clubs',
  ),

  // People.
  friends('/friends', gate: GuestGate.friends),
  addFriend('/add', argument: true, gate: GuestGate.friends, online: true),
  invite('/invite', feature: 'invite'),
  invited('/r', argument: true, feature: 'invite', online: true),
  player('/u', argument: true),
  profile('/profile'),

  // Things to have and to earn.
  shop('/shop', tabs: true),
  store('/store', tabs: true, feature: 'store'),
  stash('/stash'),
  inventory('/inventory'),
  activities('/activities', tabs: true),
  calendar('/calendar', feature: 'calendar'),
  lucky('/lucky', feature: 'lucky'),
  wallet('/wallet');

  const AppScreen(
    this.path, {
    this.argument = false,
    this.tabs = false,
    this.signedOut = false,
    this.online = false,
    this.gate,
    this.feature,
  });

  final String path;

  /// The address goes on with what the screen is about, such as a room's code.
  /// Two of these are two screens.
  final bool argument;

  /// The address goes on with a tab. All tabs are one screen.
  final bool tabs;

  /// Needs no account.
  final bool signedOut;

  /// Nothing to see or do here without a connection.
  final bool online;

  /// Closed to guests.
  final GuestGate? gate;

  /// The switch in the admin panel that turns it off.
  final String? feature;

  /// The address, with what it is about.
  String location([String? rest]) => rest == null || rest.isEmpty
      ? path
      : '$path/${Uri.encodeComponent(rest)}';

  /// The screen at [location], or null when there is none.
  static AppScreen? at(String location) {
    final segments = Uri.parse(location).pathSegments;
    final path = segments.isEmpty ? '/' : '/${segments.first}';
    for (final screen in values) {
      if (screen.path == path) return screen;
    }
    return null;
  }

  /// The same for two addresses of one screen, whatever the tab.
  static String keyOf(String location) {
    final screen = at(location);
    if (screen == null) return location;
    final segments = Uri.parse(location).pathSegments;
    return screen.argument && segments.length > 1
        ? '${screen.path}/${segments[1].toLowerCase()}'
        : screen.path;
  }
}

/// Whether [screen] can be opened by [account] now, and if not, why.
sealed class Access {
  const Access();

  factory Access.of(
    AppScreen screen,
    Account? account,
    AppConfig config, {
    bool isOnline = true,
  }) {
    if (screen.feature case final feature? when !config.has(feature)) {
      return FeatureOff(feature);
    }
    if (screen.gate case final gate? when account?.isGuest ?? false) {
      return GuestsOut(gate);
    }
    return screen.online && !isOnline ? const NeedsOnline() : const Allowed();
  }
}

final class Allowed extends Access {
  const Allowed();
}

/// Waits for a connection.
final class NeedsOnline extends Access {
  const NeedsOnline();
}

/// Only for saved players.
final class GuestsOut extends Access {
  const GuestsOut(this.gate);

  final GuestGate gate;
}

/// Switched off by the team.
final class FeatureOff extends Access {
  const FeatureOff(this.feature);

  final String feature;
}
