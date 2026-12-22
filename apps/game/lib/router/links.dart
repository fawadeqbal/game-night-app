import 'package:game_night/router/app_screen.dart';
import 'package:gn_domain/gn_domain.dart';

/// Turns an address from outside the app into one of its own.
///
/// It may be a shared link to the website, a link from the web app with a `#`,
/// an old address, or already one of ours. Anything else opens home.
String locationFromLink(Uri link) {
  final path = link.fragment.startsWith('/')
      ? Uri.tryParse(link.fragment) ?? Uri(path: '/')
      : link;
  final segments = [
    for (final segment in path.pathSegments)
      if (segment.isNotEmpty) segment,
  ];
  if (segments.isEmpty) return AppScreen.home.path;
  final rest = segments.length > 1 ? segments[1] : null;
  // The website's own names for two of them (it says `club` for a club's code,
  // the app for its id), and old addresses.
  final screen = switch (segments.first) {
    'invite' when rest != null => AppScreen.invited,
    'club' when rest != null && !rest.contains('-') => AppScreen.joinClub,
    'daily' => AppScreen.activities,
    'quick' when rest == 'ranked' => AppScreen.ranked,
    _ => AppScreen.at('/${segments.first}'),
  };
  if ((screen, rest, InviteLink.placeIn(path)) case (
    AppScreen.join,
    final code?,
    final place?,
  )) {
    return AppScreen.join.location('$code-$place');
  }
  return switch ((segments.first, screen)) {
    (_, null) => AppScreen.home.path,
    ('daily', _) => AppScreen.activities.location('daily'),
    (_, AppScreen.ranked) => AppScreen.ranked.path,
    (_, final screen?) =>
      screen.argument || screen.tabs ? screen.location(rest) : screen.path,
  };
}
