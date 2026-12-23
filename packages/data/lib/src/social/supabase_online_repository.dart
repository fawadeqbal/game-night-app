import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:supabase/supabase.dart';

/// Who is online, over the presence channel the web app uses, so both apps see
/// each other.
final class SupabaseOnlineRepository implements OnlineRepository {
  SupabaseOnlineRepository(this._backend, this._clock);

  final Backend _backend;
  final Clock _clock;

  RealtimeChannel? _channel;
  bool _isUp = false;
  bool _isSeen = false;
  Doing _doing = const Doing(DoingWhat.menu);

  late final _online = StreamController<Online?>.broadcast(
    onListen: _connect,
    onCancel: _disconnect,
  );

  @override
  Stream<Online?> watch() => _online.stream;

  /// When the player last changed their looks on this phone. The others see
  /// that it is new, and ask the server for what it is.
  int? _restyledAt;
  StreamSubscription<void>? _myLooks;
  final _news = LooksNews();
  final _restyled = StreamController<String>.broadcast();

  @override
  Stream<String> get restyled => _restyled.stream;

  void _tellLooks() {
    _restyledAt = _clock.now().millisecondsSinceEpoch;
    if (_isUp) _track();
  }

  void _findRestyled(Map<String, List<Json>> phones) {
    final me = _backend.playerId;
    for (final id in _news.of(phones, me: me, mine: _restyledAt)) {
      if (id == me) {
        _backend.copies?.changed(const {'my_progress', 'my_profile'});
      }
      _restyled.add(id);
    }
  }

  @override
  void tell(Doing doing) {
    if (doing == _doing) return;
    _doing = doing;
    if (_isUp) _track();
  }

  void _track() => unawaited(
    _channel?.track({
      'at': _clock.now().millisecondsSinceEpoch,
      'g': ?_doing.game?.id,
      's': _doing.what.id,
      if (_doing.what == DoingWhat.lobby) 'pub': _doing.isPublic,
      'looks': ?_restyledAt,
    }),
  );

  void _connect() {
    final me = _backend.playerId;
    if (me == null) return;
    _isSeen = false;
    unawaited(_beSeen());
    _myLooks = _backend.copies?.restyled.listen((_) => _tellLooks());
    final channel = _channel = _backend.client.channel(
      'online',
      opts: RealtimeChannelConfig(key: me),
    );
    channel
        .onPresenceSync((_) {
          final phones = {
            for (final player in channel.presenceState())
              player.key: [for (final p in player.presences) p.payload],
          };
          _online.add(onlineFrom(phones));
          _findRestyled(phones);
        })
        .subscribe((status, _) {
          if (!identical(channel, _channel)) return;
          _isUp = status == RealtimeSubscribeStatus.subscribed;
          _isUp ? _track() : _online.add(null);
          // The first try may have been without a connection.
          if (_isUp) unawaited(_beSeen());
        });
  }

  /// Tells the server the player was here today. Without it a guest looks gone
  /// and is deleted after 30 days, however much they play.
  Future<void> _beSeen() async {
    if (_isSeen) return;
    _isSeen = true;
    final seen = await _backend.rpc('seen', decode: (_) {});
    if (seen is! Ok) _isSeen = false;
  }

  void _disconnect() {
    final channel = _channel;
    _channel = null;
    _isUp = false;
    unawaited(_myLooks?.cancel());
    if (channel != null) unawaited(_backend.client.removeChannel(channel));
  }
}

/// Finds who changed their looks, from the times that phones say they did.
final class LooksNews {
  final _seen = <String, Set<num>>{};

  /// Whoever has a time that wasn't there before. [mine] is the one this phone
  /// says itself, for [me].
  List<String> of(Map<String, List<Json>> phones, {String? me, int? mine}) => [
    for (final MapEntry(key: player, value: all) in phones.entries)
      if ({
            for (final phone in all)
              if (phone['looks'] case final num at
                  when player != me || at != mine)
                at,
          }
          case final times when times.isNotEmpty)
        if (!(_seen[player]?.containsAll(times) ?? false)) _see(player, times),
  ];

  String _see(String player, Set<num> times) {
    // Only those that are there now, so it can't grow.
    _seen[player] = times;
    return player;
  }
}

/// Reads what every phone says about itself. A player on two phones counts
/// once, by what they did last. Any phone can send anything, so nothing here
/// trusts it.
Online onlineFrom(Map<String, List<Json>> phones) {
  num at(Json phone) => switch (phone['at']) {
    final num at => at,
    _ => 0,
  };
  return Online({
    for (final MapEntry(key: player, value: all) in phones.entries)
      if (all.isNotEmpty)
        player: _doingFrom(all.reduce((a, b) => at(b) > at(a) ? b : a)),
  });
}

Doing _doingFrom(Json phone) => Doing(
  DoingWhat.values.where((what) => what.id == phone['s']).firstOrNull ??
      DoingWhat.menu,
  game: GameKind.fromId('${phone['g']}'),
  isPublic: phone['pub'] == true,
);
