import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:game_night/app/cues.dart';
import 'package:web/web.dart' as web;

/// Short sounds through Web Audio, which starts them without a delay.
final class WebSounds implements SoundPlayer {
  /// Browsers stay silent until the first touch, so nothing is made before.
  WebSounds() {
    late final JSFunction wake;
    wake = ((web.Event _) {
      if (_audio.state == 'running') {
        for (final touch in _touches) {
          web.document.removeEventListener(touch, wake, _early);
        }
      } else {
        _audio.resume();
      }
    }).toJS;
    for (final touch in _touches) {
      web.document.addEventListener(touch, wake, _early);
    }
  }

  /// Safari on an iPhone counts the end of a touch only.
  static const _touches = ['pointerdown', 'touchend', 'click', 'keydown'];
  static final JSBoolean _early = true.toJS;

  /// A sound that took longer to get ready would come at the wrong moment.
  static const _tooLate = Duration(milliseconds: 300);

  late final _audio = web.AudioContext();
  final _sounds = <String, Future<web.AudioBuffer?>>{};

  @override
  Future<void> load(Iterable<String> files) =>
      Future.wait([for (final file in files) _get(file)]);

  Future<web.AudioBuffer?> _get(String file) => _sounds[file] ??= _read(file);

  Future<web.AudioBuffer?> _read(String file) async {
    try {
      final bytes = await rootBundle.load(file);
      // Decoding takes the buffer away, so it gets its own.
      final own = Uint8List.fromList(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      return await _audio.decodeAudioData(own.buffer.toJS).toDart;
    } on Object {
      // Then this one is silent, and read again the next time.
      _sounds.remove(file)?.ignore();
      return null;
    }
  }

  @override
  void play(String file, {double volume = 1}) => unawaited(_play(file, volume));

  Future<void> _play(String file, double volume) async {
    final waited = Stopwatch()..start();
    final sound = await _get(file);
    if (sound == null || _audio.state != 'running') return;
    if (waited.elapsed > _tooLate) return;
    final loudness = _audio.createGain()..gain.value = volume;
    loudness.connect(_audio.destination);
    _audio.createBufferSource()
      ..buffer = sound
      ..connect(loudness)
      ..start();
  }
}
