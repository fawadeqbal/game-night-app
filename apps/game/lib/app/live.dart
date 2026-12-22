import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Whether the phone has a connection.
final isOnlineProvider = NotifierProvider<IsOnlineNotifier, bool>(
  IsOnlineNotifier.new,
);

final class IsOnlineNotifier extends Notifier<bool> {
  @override
  bool build() {
    final connectivity = ref.watch(servicesProvider).connectivity;
    final changes = connectivity.watch().listen((isOnline) => state = isOnline);
    ref.onDispose(changes.cancel);
    return connectivity.isOnline;
  }
}

/// Whether the app has been in the background for a while.
final _isAwayProvider = NotifierProvider<_IsAway, bool>(_IsAway.new);

final class _IsAway extends Notifier<bool> {
  static const _after = Duration(seconds: 30);

  @override
  bool build() {
    if (ref.watch(isVisibleProvider)) return false;
    final leaving = Timer(_after, () => state = true);
    ref.onDispose(leaving.cancel);
    return false;
  }
}

/// Everyone who has the game open. Null until it is known. The app listens as
/// long as someone is signed in and looking, which is what makes them online to
/// others. A quick look at another app doesn't count as leaving.
final onlineProvider = StreamProvider<Online?>((ref) {
  final id = ref.watch(accountProvider.select((account) => account?.id));
  return id == null || ref.watch(_isAwayProvider)
      ? Stream.value(null)
      : ref.watch(servicesProvider).online.watch();
});

/// Tells the server which phone this is, once someone is signed in and there is
/// a connection.
final tellDeviceProvider = Provider<void>((ref) {
  final id = ref.watch(accountProvider.select((account) => account?.id));
  if (id == null || !ref.watch(isOnlineProvider)) return;
  unawaited(ref.watch(servicesProvider).devices.tell());
});

/// Those of [people] who are [relation], the ones [online] first, then by
/// name.
List<Person> friendsInOrder(
  Iterable<Person> people, {
  required Set<String> online,
  Relation relation = Relation.friend,
}) => [...people.where((person) => person.relation == relation)]
  ..sort((a, b) {
    int away(Person person) => online.contains(person.userId) ? 0 : 1;
    final byOnline = away(a) - away(b);
    return byOnline != 0
        ? byOnline
        : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });

/// Open rooms and searches for each game, asked again when people come, go or
/// do something else, and now and then. Runs while a screen shows it.
final trafficProvider =
    NotifierProvider.autoDispose<TrafficNotifier, List<GameTraffic>?>(
      TrafficNotifier.new,
    );

final class TrafficNotifier extends Notifier<List<GameTraffic>?> {
  static const _least = Duration(seconds: 4);
  static const _most = Duration(seconds: 15);

  Timer? _next;
  bool _isSoon = false;

  @override
  List<GameTraffic>? build() {
    ref
      ..watch(accountProvider.select((account) => account?.id))
      ..listen(onlineProvider, (_, _) => _soon())
      ..onDispose(() => _next?.cancel());
    // A new build starts over.
    _isSoon = false;
    _next = null;
    if (ref.watch(isOnlineProvider) && ref.watch(isVisibleProvider)) {
      _isSoon = true;
      _next = Timer(Duration.zero, _ask);
    }
    return stateOrNull;
  }

  void _soon() {
    if (_isSoon || _next == null) return;
    _isSoon = true;
    _next?.cancel();
    _next = Timer(_least, _ask);
  }

  Future<void> _ask() async {
    if (!ref.mounted) return;
    _isSoon = false;
    _next?.cancel();
    _next = Timer(_most, _ask);
    final result = await ref.read(servicesProvider).matchmaking.traffic();
    if (!ref.mounted) return;
    if (result case Ok(:final value)) state = value;
  }
}

/// How busy the game is, or one [GameKind] of it. Null while it isn't known.
typedef LiveNow = ({int online, int playing, int searching, int openRooms});

/// The game most people are in, or null when nobody is.
GameKind? busiestOf(Map<GameKind, LiveNow?> busy) {
  GameKind? best;
  var most = 0;
  for (final MapEntry(key: game, value: now) in busy.entries) {
    if ((now?.online ?? 0) > most) {
      most = now!.online;
      best = game;
    }
  }
  return best;
}

final liveNowProvider = Provider.autoDispose.family<LiveNow?, GameKind?>((
  ref,
  game,
) {
  final online = ref.watch(isOnlineProvider)
      ? ref.watch(onlineProvider).value
      : null;
  final traffic = ref.watch(trafficProvider) ?? const [];
  if (online == null) return null;
  int sum(int Function(GameTraffic traffic) of) => traffic
      .where((t) => game == null || t.game == game)
      .fold(0, (total, t) => total + of(t));
  final searching = online.searching(game: game);
  // Phones on an older version only show up in the database.
  final waiting = sum((t) => t.searching);
  return (
    online: online.count(game: game),
    playing: online.playing(game: game),
    searching: searching > waiting ? searching : waiting,
    openRooms: sum((t) => t.openRooms),
  );
});

/// Whether what is on show is connected in its own way, such as to a friend's
/// phone. Null while the internet is what counts.
final ownLineProvider = NotifierProvider<OwnLine, bool?>(OwnLine.new);

final class OwnLine extends Notifier<bool?> {
  final _lines = <Object, bool>{};

  @override
  bool? build() => null;

  /// [owner] is what has the line. Null when it needs none any more.
  void set(Object owner, {required bool? isUp}) => unawaited(
    // After the frame, because a provider can't change while one is built.
    Future.microtask(() {
      if (!ref.mounted) return;
      isUp == null ? _lines.remove(owner) : _lines[owner] = isUp;
      state = _lines.isEmpty ? null : !_lines.containsValue(false);
    }),
  );
}

/// Whether there is anyone to ask: the server, or a friend's phone. A line that
/// just broke mends itself, so asking over it is worth the wait.
final canAskProvider = Provider<bool>(
  (ref) => ref.watch(ownLineProvider) != null || ref.watch(isOnlineProvider),
);
