import 'package:gn_domain/gn_domain.dart';

/// The tests' clock says noon on this day.
final _noon = DateTime(2026, 12, 22, 12);

AppNotification _line(
  int id,
  NotificationCategory category,
  String kind, {
  required Duration ago,
  String? path,
  bool read = false,
  Map<String, Object?> data = const {},
}) => AppNotification(
  id: id,
  category: category,
  kind: kind,
  title: 'The server on $kind',
  body: 'More on $kind',
  at: _noon.subtract(ago),
  read: read,
  path: path,
  data: data,
);

final friendAsked = _line(
  9,
  NotificationCategory.friends,
  'friend_request',
  ago: const Duration(minutes: 4),
  path: '/friends',
  data: const {'name': 'Zara'},
);
final rewardWaits = _line(
  8,
  NotificationCategory.rewards,
  'stash',
  ago: const Duration(hours: 3),
  path: '/stash',
  data: const {'source': 'level:8', 'coins': 1500, 'gems': 2},
);
final matchReady = _line(
  7,
  NotificationCategory.games,
  'match_ready',
  ago: const Duration(hours: 20),
  path: '/t/CUP234',
  read: true,
  data: const {'name': 'Hina', 'title': 'Friday Cup'},
);
final announcement = _line(
  6,
  NotificationCategory.news,
  'announcement',
  ago: const Duration(days: 9),
  path: '/',
  read: true,
);

GameInvite inviteFrom(
  String name, {
  String code = 'ROOM23',
  String title = 'Late night',
  bool isTournament = false,
  Duration ago = const Duration(minutes: 1),
}) => GameInvite(
  id: 'invite-$name',
  fromId: name.toLowerCase(),
  fromName: name,
  isTournament: isTournament,
  code: code,
  title: title,
  at: _noon.subtract(ago),
  dismissed: false,
);
