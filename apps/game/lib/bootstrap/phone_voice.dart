import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/gn_voice.dart';

/// Somebody's voice, coming out of the speaker.
abstract interface class VoiceSound {
  void close();
}

/// Voice over WebRTC, as in the web app.
final class PhoneVoice implements VoicePhone {
  const PhoneVoice({this._play});

  /// A phone plays what comes in by itself. A browser stays silent until this
  /// plays it.
  final VoiceSound Function(MediaStreamTrack track)? _play;

  /// The phone asks the player the first time.
  @override
  Future<VoiceMic> openMic() async {
    try {
      final stream = await navigator.mediaDevices.getUserMedia({
        'audio': {
          'echoCancellation': true,
          'noiseSuppression': true,
          'autoGainControl': true,
        },
        'video': false,
      });
      return PhoneMic(stream);
    } on Object catch (error) {
      final text = '$error';
      throw text.contains('NotAllowedError')
          ? MicProblem.refused
          : text.contains('NotFoundError')
          ? MicProblem.missing
          : MicProblem.failed;
    }
  }

  @override
  VoiceLink connect(List<VoiceServer> servers) =>
      PhoneLink(servers, play: _play);

  /// On the loudspeaker, or on Bluetooth when a headset is there. What the
  /// player listens to elsewhere gets quieter and doesn't stop.
  @override
  Future<void> setInCall({required bool isOn}) async {
    try {
      if (isOn) {
        await Helper.setAndroidAudioConfiguration(
          AndroidAudioConfiguration(
            manageAudioFocus: true,
            androidAudioMode: AndroidAudioMode.inCommunication,
            androidAudioFocusMode: AndroidAudioFocusMode.gainTransientMayDuck,
            androidAudioStreamType: AndroidAudioStreamType.voiceCall,
            androidAudioAttributesUsageType:
                AndroidAudioAttributesUsageType.voiceCommunication,
            androidAudioAttributesContentType:
                AndroidAudioAttributesContentType.speech,
          ),
        );
        await Helper.setSpeakerphoneOnButPreferBluetooth();
      } else {
        if (defaultTargetPlatform == TargetPlatform.android) {
          await Helper.clearAndroidCommunicationDevice();
        }
        await Helper.setAppleAudioIOMode(AppleAudioIOMode.none);
      }
    } on Object {
      // Then it sounds wherever the phone likes.
      return;
    }
  }
}

final class PhoneMic implements VoiceMic {
  PhoneMic(this._stream);

  final MediaStream _stream;
  final _lost = Completer<void>();

  MediaStreamTrack get track => _stream.getAudioTracks().first
    ..onEnded = () {
      if (!_lost.isCompleted) _lost.complete();
    };

  @override
  void setOn({required bool isOn}) => track.enabled = isOn;

  @override
  Future<void> get lost => _lost.future;

  @override
  Future<void> close() async {
    for (final track in _stream.getTracks()) {
      await track.stop();
    }
    await _stream.dispose();
  }
}

final class PhoneLink implements VoiceLink {
  PhoneLink(List<VoiceServer> servers, {this._play})
    : _settings = _settingsFor(servers) {
    _connection = _connect();
    // Whoever uses it hears of the failure; without a user there is none.
    _connection.ignore();
  }

  final VoiceSound Function(MediaStreamTrack track)? _play;
  Map<String, Object?> _settings;
  late final Future<RTCPeerConnection> _connection;
  final _states = StreamController<LinkState>.broadcast();
  final _candidates = StreamController<Map<String, Object?>>.broadcast();
  RTCRtpTransceiver? _line;
  MediaStreamTrack? _theirs;
  VoiceSound? _sound;
  PhoneMic? _mic;
  bool _isHeard = true;
  bool _isClosed = false;

  @override
  LinkState state = LinkState.fresh;

  @override
  Stream<LinkState> get states => _states.stream;

  @override
  Stream<Map<String, Object?>> get candidates => _candidates.stream;

  static Map<String, Object?> _settingsFor(List<VoiceServer> servers) => {
    'sdpSemantics': 'unified-plan',
    'iceCandidatePoolSize': 2,
    'iceServers': [
      for (final server in servers)
        {
          'urls': server.urls,
          'username': ?server.username,
          'credential': ?server.credential,
        },
    ],
  };

  Future<RTCPeerConnection> _connect() async {
    final connection = await createPeerConnection(_settings);
    return connection
      ..onConnectionState = _onState
      ..onIceCandidate = (candidate) {
        // An empty one means there are no more.
        if (_isClosed || (candidate.candidate ?? '').isEmpty) return;
        _candidates.add(
          (candidate.toMap() as Map<Object?, Object?>).cast<String, Object?>(),
        );
      }
      ..onTrack = (event) {
        if (_isClosed) return;
        _theirs = event.track;
        event.track.enabled = _isHeard;
        _sound?.close();
        _sound = _play?.call(event.track);
      };
  }

  void _onState(RTCPeerConnectionState next) {
    if (_isClosed) return;
    state = switch (next) {
      RTCPeerConnectionState.RTCPeerConnectionStateNew => LinkState.fresh,
      RTCPeerConnectionState.RTCPeerConnectionStateConnecting =>
        LinkState.connecting,
      RTCPeerConnectionState.RTCPeerConnectionStateConnected =>
        LinkState.connected,
      RTCPeerConnectionState.RTCPeerConnectionStateDisconnected =>
        LinkState.disconnected,
      RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
      RTCPeerConnectionState.RTCPeerConnectionStateClosed => LinkState.failed,
    };
    _states.add(state);
  }

  @override
  Future<Map<String, Object?>> offer({bool restart = false}) async {
    final connection = await _connection;
    _line ??= await connection.addTransceiver(
      kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
      init: RTCRtpTransceiverInit(direction: TransceiverDirection.SendRecv),
    );
    await _attach();
    final offer = await connection.createOffer({
      if (restart) 'iceRestart': true,
    });
    await connection.setLocalDescription(offer);
    return _plain(offer);
  }

  @override
  Future<Map<String, Object?>> answer(Map<String, Object?> offer) async {
    final connection = await _connection;
    await connection.setRemoteDescription(_description(offer));
    _line ??= (await connection.getTransceivers()).firstOrNull;
    await _attach();
    final answer = await connection.createAnswer();
    await connection.setLocalDescription(answer);
    return _plain(answer);
  }

  @override
  Future<void> accept(Map<String, Object?> answer) async =>
      (await _connection).setRemoteDescription(_description(answer));

  @override
  Future<void> addCandidate(Map<String, Object?> candidate) async =>
      (await _connection).addCandidate(
        RTCIceCandidate(
          candidate['candidate'] as String?,
          candidate['sdpMid'] as String?,
          (candidate['sdpMLineIndex'] as num?)?.toInt(),
        ),
      );

  static RTCSessionDescription _description(Map<String, Object?> data) =>
      RTCSessionDescription(data['sdp'] as String?, data['type'] as String?);

  static Map<String, Object?> _plain(RTCSessionDescription description) => {
    'type': description.type,
    'sdp': description.sdp,
  };

  /// Both ways from the start, so a microphone that comes later needs no new
  /// offer.
  Future<void> _attach() async {
    final line = _line;
    if (line == null || _isClosed) return;
    await line.setDirection(TransceiverDirection.SendRecv);
    await line.sender.replaceTrack(_mic?.track);
  }

  @override
  void send(VoiceMic? mic) {
    _mic = mic as PhoneMic?;
    unawaited(_quietly(_attach));
  }

  @override
  void setHeard({required bool isOn}) {
    _isHeard = isOn;
    _theirs?.enabled = isOn;
  }

  @override
  void useServers(List<VoiceServer> servers) {
    _settings = _settingsFor(servers);
    unawaited(
      _quietly(() async => (await _connection).setConfiguration(_settings)),
    );
  }

  @override
  Future<({double mine, double theirs})> levels() async {
    var mine = 0.0;
    var theirs = 0.0;
    for (final report in await (await _connection).getStats()) {
      final values = report.values;
      if (values['kind'] != 'audio') continue;
      final level = switch (values['audioLevel']) {
        final num level => level.toDouble(),
        final String level => double.tryParse(level) ?? 0,
        _ => 0.0,
      };
      if (report.type == 'media-source') mine = level;
      if (report.type == 'inbound-rtp') theirs = level;
    }
    return (mine: mine, theirs: theirs);
  }

  @override
  Future<void> close() async {
    if (_isClosed) return;
    _isClosed = true;
    _sound?.close();
    await _quietly(() async {
      final connection = await _connection;
      await connection.close();
      await connection.dispose();
    });
    await (_states.close(), _candidates.close()).wait;
  }

  /// It may be closed by the time this is done.
  static Future<void> _quietly(Future<void> Function() work) async {
    try {
      await work();
    } on Object {
      return;
    }
  }
}
