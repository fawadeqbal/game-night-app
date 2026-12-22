import 'dart:async';
import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/src/voice_mesh.dart';
import 'package:gn_voice/src/voice_message.dart';
import 'package:gn_voice/src/voice_phone.dart';
import 'package:gn_voice/src/voice_state.dart';

/// This player in a room's voice, from joining to leaving.
///
/// Everyone connects to everyone, and finds the others through the room's own
/// messages: [send] tells the room, [receive] takes what it says. It speaks
/// the web app's language (its `js/voice.js`), so both can talk together:
///
/// - Joining says `hello`, and a `ping` every few seconds says "still here".
///   A ping from someone unknown counts as a hello, so a lost one heals.
/// - Only the lower id makes offers, so two never cross. A connection that
///   fails or hangs is restarted, and after two tries built again.
/// - Each join has its own session, and each built connection its own number,
///   so late messages for an older one are left out.
final class VoiceCall {
  VoiceCall({
    required this.me,
    required this.name,
    required this._phone,
    required this._send,
    required this._servers,
    this._clock = const SystemClock(),
    Random? random,
  }) : _session = _newSession(random ?? Random.secure());

  final String me;
  final String name;
  final VoicePhone _phone;
  final void Function(Map<String, Object?> message) _send;

  /// Asked when joining, and again before the relay's password runs out.
  final Future<List<VoiceServer>> Function() _servers;
  final Clock _clock;
  final String _session;

  /// People in voice at once, this player included.
  static const mostPeople = 8;

  static const _ping = Duration(seconds: 4);

  static const _micWait = Duration(seconds: 20);
  static const _serverWait = Duration(seconds: 12);
  static const _serverAge = Duration(hours: 4);
  static const _betweenServers = Duration(seconds: 10);
  static const _listenEvery = Duration(milliseconds: 400);

  late final _mesh = VoiceMesh(
    me: me,
    most: mostPeople - 1,
    phone: _phone,
    clock: _clock,
    tellOne: _tellOne,
    isMuted: () => _isMuted,
    onChanged: _changed,
    onNoWay: _askForRelay,
  );
  final _states = StreamController<VoiceState>.broadcast(sync: true);
  final _timers = <Timer>[];
  late final int _since;
  List<VoiceServer> _known = const [];
  DateTime? _askedServers;
  DateTime? _pinged;
  VoiceMic? _mic;
  MicProblem? _micProblem;
  bool _isAskingMic = false;
  bool _isMuted = false;
  bool _isDeaf = false;
  VoicePhase _phase = VoicePhase.joining;
  VoiceEnd? _end;
  VoiceState _shown = const VoiceState();

  VoiceState get state => _shown;
  Stream<VoiceState> get states => _states.stream;

  bool get _isOver => _phase == VoicePhase.over;

  static String _newSession(Random random) =>
      [for (var i = 0; i < 16; i++) random.nextInt(36).toRadixString(36)]
          .join();

  /// Gets the microphone and the servers ready and says hello. Without a
  /// microphone the player listens.
  Future<void> join() async {
    _since = _clock.now().millisecondsSinceEpoch;
    _askedServers = _clock.now();
    await _phone.setInCall(isOn: true);
    await (_openMic(isMuted: false), _askServers()).wait;
    if (_isOver) return;
    _phase = VoicePhase.on;
    _timers
      ..add(Timer.periodic(const Duration(seconds: 1), (_) => _watch()))
      ..add(Timer.periodic(_listenEvery, (_) => unawaited(_mesh.listen())));
    resync();
    _changed();
  }

  /// Says hello again, such as when the room is back after a lost connection.
  void resync() {
    if (_phase != VoicePhase.on) return;
    _pinged = _clock.now();
    _tell('hello', {'muted': _isMuted});
  }

  void leave() => _finish(VoiceEnd.left);

  void setMuted({required bool isMuted}) {
    if (_phase != VoicePhase.on) return;
    if (!isMuted && _mic == null) {
      if (!_isAskingMic) unawaited(_openMic(isMuted: false, tells: true));
      return;
    }
    _isMuted = isMuted;
    _mic?.setOn(isOn: !isMuted);
    _tell('mute', {'muted': isMuted});
    _changed();
  }

  void setDeaf({required bool isDeaf}) {
    _isDeaf = isDeaf;
    _mesh.play(isDeaf: isDeaf);
    _changed();
  }

  /// Never plays those with these ids: players muted or blocked by this one.
  void silence(Set<String> ids) => _mesh.play(silenced: ids);

  /// The phone moved between Wi-Fi and mobile data, or is back online. The old
  /// way is dead even if it doesn't know yet.
  void networkChanged() {
    if (_phase != VoicePhase.on) return;
    _pinged = null;
    _watch();
    _mesh.restart();
  }

  // ---- the microphone and the servers ----

  Future<void> _openMic({required bool isMuted, bool tells = false}) async {
    _isAskingMic = true;
    if (_micProblem != null) {
      _micProblem = null;
      _changed();
    }
    final opening = _phone.openMic();
    try {
      final mic = await opening.timeout(_micWait);
      if (_isOver) return unawaited(mic.close());
      _mic = mic..setOn(isOn: !isMuted);
      _isMuted = isMuted;
      _micProblem = null;
      unawaited(mic.lost.then((_) => _onMicLost(mic)));
      if (tells) _tell('mute', {'muted': isMuted});
    } on Object catch (error) {
      // One that comes after all must not stay open.
      if (error is TimeoutException) {
        unawaited(opening.then((mic) => mic.close()).onError((_, _) {}));
      }
      _isMuted = true;
      _micProblem = error is MicProblem ? error : MicProblem.failed;
    } finally {
      _isAskingMic = false;
    }
    _mesh.mic = _mic;
    _changed();
  }

  void _onMicLost(VoiceMic mic) {
    if (_isOver || _mic != mic) return;
    _mic = null;
    _isMuted = true;
    _micProblem = MicProblem.failed;
    unawaited(mic.close());
    _tell('mute', {'muted': true});
    _mesh.mic = _mic;
    _changed();
  }

  Future<void> _askServers() async {
    _askedServers = _clock.now();
    try {
      final servers = await _servers().timeout(_serverWait);
      if (_isOver || servers.isEmpty) return;
      _known = servers;
      _mesh.servers = servers;
    } on Object {
      // Two phones often find each other without any.
      return;
    }
  }

  // ---- messages ----

  void _tell(String what, [Map<String, Object?> more = const {}]) => _send({
    't': what,
    'from': me,
    'sid': _session,
    'at': _since,
    'name': name,
    ...more,
  });

  void _tellOne(
    String what,
    String id,
    String session, [
    Map<String, Object?> more = const {},
  ]) => _tell(what, {'to': id, 'toSid': session, ...more});

  /// Something another phone said. Anything that makes no sense is left out.
  void receive(Map<String, Object?> data) {
    final message = VoiceMessage.of(data);
    if (message == null || _isOver) return;
    if (message.from == me) {
      final isNewer = message.session != _session && message.since > _since;
      if (message.what == 'hello' && isNewer) _finish(VoiceEnd.elsewhere);
      return;
    }
    // Hello goes out once this phone is ready, and brings them all back.
    if (!message.isFor(me, _session) || _phase == VoicePhase.joining) return;
    switch (message.what) {
      case 'dup':
        _finish(VoiceEnd.elsewhere);
      case 'full':
        if (_mesh.isEmpty) _finish(VoiceEnd.full);
      case _:
        _mesh.receive(message);
    }
  }

  bool _isOlder(DateTime? at, Duration age) =>
      at == null || _clock.now().difference(at) > age;

  /// Every second: says "still here" now and then, and looks after the others.
  void _watch() {
    if (_pinged == null || !_clock.now().isBefore(_pinged!.add(_ping))) {
      _pinged = _clock.now();
      _tell('ping', {'muted': _isMuted});
    }
    _mesh.watch();
    if (_isOlder(_askedServers, _serverAge)) unawaited(_askServers());
  }

  /// Without the relay a phone on mobile data often can't be reached.
  void _askForRelay() {
    if (!_known.any((server) => server.isRelay) &&
        _isOlder(_askedServers, _betweenServers)) {
      unawaited(_askServers());
    }
  }

  void _finish(VoiceEnd end) {
    if (_isOver) return;
    if (_phase == VoicePhase.on) _tell('bye');
    _phase = VoicePhase.over;
    _end = end;
    for (final timer in _timers) {
      timer.cancel();
    }
    _mesh.close();
    final mic = _mic;
    _mic = null;
    if (mic != null) unawaited(mic.close());
    unawaited(_phone.setInCall(isOn: false));
    _changed();
    unawaited(_states.close());
  }

  void _changed() {
    final now = VoiceState(
      phase: _phase,
      isMuted: _isMuted,
      isDeaf: _isDeaf,
      isTalking: !_isMuted && _mesh.hearsMe,
      micProblem: _micProblem,
      end: _end,
      people: _mesh.people,
    );
    if (now == _shown || _states.isClosed) return;
    _shown = now;
    _states.add(now);
  }
}
