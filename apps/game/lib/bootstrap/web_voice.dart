import 'dart:async';
import 'dart:js_interop';

import 'package:dart_webrtc/dart_webrtc.dart';
import 'package:game_night/bootstrap/phone_voice.dart';
import 'package:game_night/bootstrap/web_touches.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/gn_voice.dart';
import 'package:web/web.dart' as web;

/// Voice in a browser, which plays nobody unless the page does.
final class WebVoice implements VoicePhone {
  const WebVoice();

  static const _voice = PhoneVoice(play: WebVoiceSound.new);

  @override
  Future<VoiceMic> openMic() => _voice.openMic();

  @override
  VoiceLink connect(List<VoiceServer> servers) => _voice.connect(servers);

  /// Safari on an iPhone otherwise turns everything down, or moves it to the
  /// ear, once the microphone is open. Other browsers have no such setting.
  @override
  Future<void> setInCall({required bool isOn}) async =>
      _audioSession?.type = isOn ? 'play-and-record' : 'auto';
}

@JS('navigator.audioSession')
external _AudioSession? get _audioSession;

extension type _AudioSession(JSObject _) implements JSObject {
  external set type(String type);
}

/// One person's voice, in an audio element that nobody sees.
final class WebVoiceSound implements VoiceSound {
  WebVoiceSound(MediaStreamTrack track) {
    final sound = web.MediaStream()
      ..addTrack((track as MediaStreamTrackWeb).jsTrack);
    _element.srcObject = sound;
    web.document.body?.append(_element);
    _stopListening = onEveryTouch(_start);
    _start();
  }

  final _element = web.HTMLAudioElement()..autoplay = true;
  late final void Function() _stopListening;

  /// A browser may refuse until the next touch, such as to someone who only
  /// listens. A phone call can stop it too.
  void _start() {
    if (_element.paused) _element.play().toDart.ignore();
  }

  @override
  void close() {
    _stopListening();
    _element
      ..pause()
      ..srcObject = null
      ..remove();
  }
}
