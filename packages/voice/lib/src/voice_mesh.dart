import 'dart:async';
import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/src/voice_message.dart';
import 'package:gn_voice/src/voice_peer.dart';
import 'package:gn_voice/src/voice_phone.dart';
import 'package:gn_voice/src/voice_state.dart';

typedef TellOne = void Function(
  String what,
  String id,
  String session, [
  Map<String, Object?> more,
]);

/// The connections to everyone else in voice: made, mended and let go.
final class VoiceMesh {
  VoiceMesh({
    required this.me,
    required this.most,
    required this._phone,
    required this._clock,
    required this._tellOne,
    required this._isMuted,
    required this._onChanged,
    required this._onNoWay,
  });

  final String me;

  /// Others at once.
  final int most;
  final VoicePhone _phone;
  final Clock _clock;
  final TellOne _tellOne;
  final bool Function() _isMuted;
  final void Function() _onChanged;

  /// A connection doesn't come about: a relay may help.
  final void Function() _onNoWay;

  /// Without a ping for this long, and without sound, someone is gone.
  static const _gone = Duration(seconds: 20);

  /// Without a ping for this long they are gone, even with sound.
  static const _silent = Duration(seconds: 75);

  /// Connecting for this long hangs.
  static const _stuck = Duration(seconds: 15);
  static const _broken = Duration(seconds: 5);
  static const _betweenFixes = Duration(seconds: 8);
  static const _talkLasts = Duration(milliseconds: 700);
  static const _loud = .03;

  final _peers = <String, VoicePeer>{};
  List<VoiceServer> _servers = const [];
  Set<String> _silenced = const {};
  VoiceMic? _mic;
  bool _isDeaf = false;
  bool _isListening = false;
  DateTime? _lastLoud;
  int _numbers = 0;

  bool get isEmpty => _peers.isEmpty;

  /// Whether this player is talking.
  bool get hearsMe => !_isOlder(_lastLoud, _talkLasts);

  List<VoicePerson> get people => [
    for (final MapEntry(key: id, value: peer) in _peers.entries)
      VoicePerson(
        id: id,
        name: peer.name,
        isMuted: peer.isMuted,
        reach: peer.reach,
        isTalking: !peer.isMuted && !_isOlder(peer.lastLoud, _talkLasts),
      ),
  ];

  // ignore: avoid_setters_without_getters, what it is given is not asked back.
  set mic(VoiceMic? mic) {
    _mic = mic;
    for (final peer in _peers.values) {
      peer.link.send(mic);
    }
  }

  // ignore: avoid_setters_without_getters, the same.
  set servers(List<VoiceServer> servers) {
    _servers = servers;
    for (final peer in _peers.values) {
      peer.link.useServers(servers);
    }
  }

  void play({bool? isDeaf, Set<String>? silenced}) {
    _isDeaf = isDeaf ?? _isDeaf;
    _silenced = silenced ?? _silenced;
    for (final MapEntry(key: id, value: peer) in _peers.entries) {
      peer.link.setHeard(isOn: _plays(id));
    }
  }

  bool _plays(String id) => !_isDeaf && !_silenced.contains(id);

  void close() => _peers.keys.toList().forEach(_drop);

  void receive(VoiceMessage message) {
    final VoiceMessage(:what, :from, :session, :since, :number, :data) =
        message;
    var peer = _peers[from];
    if (peer != null && session != null && peer.session != session) {
      if (since < peer.since) return _tellOne('dup', from, session);
      // They came back: start over.
      _drop(from);
      peer = null;
    }
    if (what == 'bye') {
      _drop(from);
      return _onChanged();
    }
    if (session == null) return;
    peer?.heardAt = _clock.now();
    if (message.name case final name?) peer?.name = name;
    VoicePeer? welcome() {
      if (_peers.length >= most) {
        _tellOne('full', from, session);
        return null;
      }
      return _add(from, session, since, message.name ?? '');
    }

    switch (what) {
      case 'hello' || 'ping' || 're':
        final isNew = peer == null;
        final known = peer ?? welcome();
        if (known == null) return;
        known.isMuted = message.isMuted ?? known.isMuted;
        if (what == 'hello' || (isNew && what == 'ping')) {
          _tellOne('re', from, session, {'muted': _isMuted()});
        }
        if (isNew && _offers(from)) unawaited(_offer(from));
        _onChanged();
      case 'mute' when peer != null:
        peer.isMuted = message.isMuted ?? false;
        _onChanged();
      case 'offer' when data != null && !_offers(from):
        final known = peer ?? welcome();
        if (known != null) unawaited(_onOffer(from, known, number, data));
      case 'answer' when data != null && peer != null:
        unawaited(_onAnswer(peer, number, data));
      case 'ice' when data != null && peer != null:
        _onCandidate(peer, number ?? peer.number, data);
      // They can't hear this side, even if it thinks all is well.
      case 'nudge' when peer != null && _offers(from):
        _fix(from, peer);
    }
  }

  Future<void> _onOffer(
    String id,
    VoicePeer known,
    int? sent,
    Map<String, Object?> offer,
  ) async {
    final number = sent ?? known.number;
    if (number < known.number) return;
    // They built a new connection.
    final peer = number > known.number && known.isDescribed
        ? _renew(id, known)
        : known;
    peer.number = number;
    try {
      final answer = await peer.link.answer(offer);
      if (_peers[id] != peer) return;
      peer.isDescribed = true;
      _tellOne('answer', id, peer.session, {'cg': number, 'd': answer});
      await peer.addKept();
    } on Object {
      // The watch over stuck connections asks for another.
      return;
    }
  }

  Future<void> _onAnswer(
    VoicePeer peer,
    int? number,
    Map<String, Object?> answer,
  ) async {
    if (!peer.isWaiting || (number != null && number != peer.number)) return;
    peer.isWaiting = false;
    try {
      await peer.link.accept(answer);
      peer.isDescribed = true;
      await peer.addKept();
    } on Object {
      return;
    }
  }

  void _onCandidate(VoicePeer peer, int number, Candidate candidate) {
    if (number < peer.number) return;
    if (number == peer.number && peer.isDescribed) {
      unawaited(peer.add(candidate));
    } else {
      peer.keep(number, candidate);
    }
  }

  /// Whether this side makes the offers to [id].
  bool _offers(String id) => me.compareTo(id) < 0;

  VoicePeer _add(String id, String session, int since, String name) {
    final now = _clock.now();
    if (_offers(id)) _numbers = max(now.millisecondsSinceEpoch, _numbers + 1);
    final link = _phone.connect(_servers);
    final peer = VoicePeer(
      link: link,
      session: session,
      since: since,
      name: name,
      number: _offers(id) ? _numbers : 0,
      now: now,
    );
    _peers[id] = peer;
    link
      ..send(_mic)
      ..setHeard(isOn: _plays(id));
    peer
      ..listen(
        link.candidates,
        (candidate) =>
            _tellOne('ice', id, session, {'cg': peer.number, 'd': candidate}),
      )
      ..listen(link.states, (state) {
        peer.changedAt = _clock.now();
        if (state == LinkState.connected) peer.tries = 0;
        if (state == LinkState.failed) _fix(id, peer);
        _onChanged();
      });
    return peer;
  }

  void _drop(String id) => _peers.remove(id)?.close();

  Future<void> _offer(String id, {bool restart = false}) async {
    final peer = _peers[id];
    if (peer == null || peer.isOffering) return;
    peer.isOffering = true;
    try {
      final offer = await peer.link.offer(restart: restart);
      if (_peers[id] != peer) return;
      peer
        ..isWaiting = true
        ..changedAt = _clock.now();
      _tellOne('offer', id, peer.session, {'cg': peer.number, 'd': offer});
    } on Object {
      // The watch over stuck connections tries again.
      return;
    } finally {
      peer.isOffering = false;
    }
  }

  /// A new connection to the same session of theirs.
  VoicePeer _renew(String id, VoicePeer old) {
    _drop(id);
    final peer = _add(id, old.session, old.since, old.name)..takeOver(old);
    if (_offers(id)) unawaited(_offer(id));
    _onChanged();
    return peer;
  }

  /// One that failed or hangs. The side that makes the offers restarts it, and
  /// after two tries builds another. The other side asks for it.
  void _fix(String id, VoicePeer peer) {
    final now = _clock.now();
    if (peer.fixedAt case final at? when now.difference(at) < _betweenFixes) {
      return;
    }
    peer
      ..fixedAt = now
      ..tries += 1;
    _onNoWay();
    if (!_offers(id)) return _tellOne('nudge', id, peer.session);
    if (peer.tries > 2) {
      peer.tries = 0;
      _renew(id, peer);
    } else {
      unawaited(_offer(id, restart: true));
    }
  }

  bool _isOlder(DateTime? at, Duration age) =>
      at == null || _clock.now().difference(at) > age;

  /// Lets go of those who vanished without a goodbye, and mends the rest.
  void watch() {
    for (final MapEntry(key: id, value: peer) in _peers.entries.toList()) {
      final state = peer.link.state;
      final isConnected = state == LinkState.connected;
      if (_isOlder(peer.heardAt, isConnected ? _silent : _gone)) {
        _drop(id);
        _onChanged();
        continue;
      }
      final isBad = switch (state) {
        LinkState.failed => true,
        LinkState.disconnected => _isOlder(peer.changedAt, _broken),
        LinkState.fresh ||
        LinkState.connecting => _isOlder(peer.changedAt, _stuck),
        LinkState.connected => false,
      };
      if (isBad) _fix(id, peer);
    }
  }

  /// Looks for a new way to everyone, now.
  void restart() {
    for (final MapEntry(key: id, value: peer) in _peers.entries.toList()) {
      peer
        ..fixedAt = null
        ..tries = min(peer.tries, 1);
      _fix(id, peer);
    }
  }

  /// Who is talking, for the ring around their picture.
  Future<void> listen() async {
    if (_isListening) return;
    _isListening = true;
    try {
      for (final peer in _peers.values.toList()) {
        if (peer.link.state != LinkState.connected) continue;
        final (:mine, :theirs) = await peer.link.levels();
        if (mine > _loud) _lastLoud = _clock.now();
        if (theirs > _loud) peer.lastLoud = _clock.now();
      }
    } on Object {
      // Closed while it was asked.
      return;
    } finally {
      _isListening = false;
    }
    _onChanged();
  }
}
