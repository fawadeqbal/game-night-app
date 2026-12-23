import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:supabase/supabase.dart';

/// Who is online, over the presence channel the web app uses, so both apps see
/// each other.
///
/// The library doesn't join again after the server refuses or closes a channel,
/// such as for an expired sign-in, so this opens a new one until it has heard
/// who is there.
final class SupabaseOnlineRepository implements OnlineRepository {
  SupabaseOnlineRepository(this._backend, this._clock);

  /// The library gives a join ten seconds.
  static const _patience = Duration(seconds: 12);
  static const _longestWait = Duration(seconds: 30);

  /// The server closes the channel of a phone that says more than 5 things at
  /// once, or more than one every 6 seconds after that. This stays below it.
  static const _mostAtOnce = 4;
  static const _sayAgainAfter = Duration(seconds: 7);

  final Backend _backend;
  final Clock _clock;

  RealtimeChannel? _channel;
  bool _isUp = false;
  bool _hasHeard = false;
  bool _isSeen = false;
  Doing _doing = const Doing(DoingWhat.menu);

  Timer? _retry;
  int _tries = 0;

  int _sayings = _mostAtOnce;
  bool _isUnsaid = false;
  Timer? _refill;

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

  /// Says what the player does now, or as soon as the server allows it.
  void _track() {
    _isUnsaid = _sayings == 0;
    if (_isUnsaid) return;
    _sayings--;
    _refill ??= Timer.periodic(_sayAgainAfter, (_) {
      _sayings++;
      if (_isUnsaid) _track();
      if (_sayings == _mostAtOnce) _stopRefill();
    });
    unawaited(
      _channel?.track({
        'at': _clock.now().millisecondsSinceEpoch,
        'g': ?_doing.game?.id,
        's': _doing.what.id,
        if (_doing.what == DoingWhat.lobby) 'pub': _doing.isPublic,
        'looks': ?_restyledAt,
      }),
    );
  }

  void _stopRefill() {
    _refill?.cancel();
    _refill = null;
  }

  void _connect() {
    _isSeen = false;
    _tries = 0;
    _myLooks = _backend.copies?.restyled.listen((_) => _tellLooks());
    _open();
  }

  void _open() {
    final me = _backend.playerId;
    if (me == null) return _retryIn(_nextWait());
    unawaited(_beSeen());
    final channel = _channel = _backend.client.channel(
      'online',
      opts: RealtimeChannelConfig(key: me),
    );
    _retryIn(_patience);
    channel
        .onPresenceSync((_) {
          if (!identical(channel, _channel)) return;
          _hasHeard = true;
          _restIfWell();
          final phones = {
            for (final player in channel.presenceState())
              player.key: [for (final p in player.presences) p.payload],
          };
          _online.add(onlineFrom(phones));
          _findRestyled(phones);
        })
        .subscribe((status, _) {
          if (!identical(channel, _channel)) return;
          status == RealtimeSubscribeStatus.subscribed ? _onUp() : _onDown();
        });
  }

  void _onUp() {
    _isUp = true;
    // The server counts from zero for every join.
    _stopRefill();
    _sayings = _mostAtOnce;
    _track();
    // The first try may have been without a connection.
    unawaited(_beSeen());
    _retryIn(_patience);
    _restIfWell();
  }

  void _onDown() {
    _isUp = _hasHeard = false;
    _online.add(null);
    _retryIn(_nextWait());
  }

  void _restIfWell() {
    if (!_isUp || !_hasHeard) return;
    _retry?.cancel();
    _tries = 0;
  }

  /// 1, 2, 4, 8 and 16 seconds, then always the longest.
  Duration _nextWait() =>
      _tries < 5 ? Duration(seconds: 1 << _tries) : _longestWait;

  void _retryIn(Duration wait) {
    _retry?.cancel();
    _retry = Timer(wait, () => unawaited(_again()));
  }

  Future<void> _again() async {
    // While the library is still connecting, a new channel would only wait in
    // the same line. It gives up on its own only when it is disconnected.
    final line = _backend.client.realtime.connectionState;
    if (_channel != null && line != 'open' && line != 'disconnected') {
      return _retryIn(_nextWait());
    }
    _tries++;
    // The old one first, so that the server never has two of them.
    await _leave();
    if (_online.hasListener && _channel == null) _open();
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
    unawaited(_myLooks?.cancel());
    unawaited(_leave());
  }

  Future<void> _leave() async {
    final channel = _channel;
    _channel = null;
    _isUp = _hasHeard = _isUnsaid = false;
    _retry?.cancel();
    _stopRefill();
    if (channel != null) await _backend.client.removeChannel(channel);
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
